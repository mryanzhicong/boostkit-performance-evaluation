# 空闲即触发：bolt 性能测试定时调度

目标：**两个专用的性能 runner 一旦空闲，就自动派发一次 bolt 性能测试**，不需要人盯着
GitHub 网页或终端。这样可以避免在 aarch64/x86_64 还在跑别的任务时把 bolt 运行排在
队列里等几个小时（工作流用 `concurrency: dedicated-performance-runners` 串行化）。

## 组成

| 文件 / 位置 | 作用 |
|---|---|
| `doc/ci/bolt-idle-trigger.sh` | 调度脚本：查 runner 是否忙碌、查是否有排队/运行中的 run，都空闲才派发 |
| `/etc/cron.d/bolt-idle-trigger`（runner 宿主） | 每 10 分钟跑一次脚本 |
| `/opt/ci-bolt/gh-token` | GitHub token（root 600；需要 `actions:write` 权限） |
| `/opt/ci-bolt/state/last-dispatch` | 上次派发时间（冷却判断，默认 6 小时） |
| `/opt/ci-bolt/state/disabled` | 存在即暂停自动派发 |
| `/opt/ci-bolt/config` | 可选覆盖：`SOFTWARE/ARCH/VARIANT/BRANCH/COOLDOWN_HOURS` 等 |

判定“空闲”的条件：

- `GET /repos/{repo}/actions/runs?status={queued,in_progress,waiting}` 为空：没有任何工作流
  run（不只看 bolt，任何工作流都算，因为 runner 是共享的）。
- `/actions/runners` 需要仓库管理员或 runners 细粒度权限，CI token 没有，故不采用；
  宿主机上历史遗留的 `boostkit-*` 容器不参与判定（它们不影响新 run 的容器名）。

两条都满足且冷却已过，才 `POST .../actions/workflows/performance-test-blue.yml/dispatches`
（默认 `bolt 1.0.0-SNAPSHOT / x86_64 / base`）。

## 部署（在 121.37.54.42 等能访问 api.github.com 的 runner 宿主上，root 执行）

```bash
install -d -m 700 /opt/ci-bolt/state
printf '%s' "$GH_TOKEN" > /opt/ci-bolt/gh-token && chmod 600 /opt/ci-bolt/gh-token
install -m 755 doc/ci/bolt-idle-trigger.sh /opt/ci-bolt/bolt-idle-trigger.sh

cat >/opt/ci-bolt/config <<'EOF'
BRANCH=codex/adapter-bolt-spark-3.5.2
ARCH=x86_64
VARIANT=base
COOLDOWN_HOURS=6
EOF

cat >/etc/cron.d/bolt-idle-trigger <<'EOF'
*/10 * * * * root /opt/ci-bolt/bolt-idle-trigger.sh >>/var/log/bolt-idle-trigger.log 2>&1
EOF
chmod 644 /etc/cron.d/bolt-idle-trigger
```

冒烟检查：

```bash
/opt/ci-bolt/bolt-idle-trigger.sh            # 会打印 busy / cooldown / dispatched
tail -20 /var/log/bolt-idle-trigger.log
```

## 运维

- **暂停**：`touch /opt/ci-bolt/state/disabled`；恢复：删除该文件。
- **只跑一次就停**：派发后脚本不会重复派发，因为 `last-dispatch` 在冷却期内（默认 6h）；
  另外只要那一次 run 还在排队/运行，空闲判定也不成立。
- **改成双架构**：`/opt/ci-bolt/config` 里写 `ARCH=all`，或 `VARIANT=optimized`。
- **换触发目标**：`SOFTWARE/ARCH/VARIANT` 都是环境变量，可指向其它组件（脚本本身与
  bolt 无关，只是默认值）。
- 派发失败（网络/权限）时脚本打印 `ERROR` 退出码非 0，cron 日志里可见；不会重试风暴，
  下一个 10 分钟周期再试。

## 注意

- token 是长期凭据：只放在 runner 宿主的 root-only 文件里，不要进仓库、不要贴到 PR；
  如果泄露，去 GitHub → Settings → Developer settings 撤销。
- 冷却时间按需要调；跑 `optimized` 变体时建议加大，因为一次双架构运行可能要 4–6 小时。
