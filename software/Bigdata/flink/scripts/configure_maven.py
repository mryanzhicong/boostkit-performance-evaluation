#!/usr/bin/env python3
"""Write a private Maven settings file, including the workflow proxy if present."""

from __future__ import annotations

import os
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote, urlsplit


def main() -> int:
    target = Path(sys.argv[1])
    root = ET.Element("settings", xmlns="http://maven.apache.org/SETTINGS/1.0.0")
    # x86 Runner 直连 repo.maven.apache.org 只有几十 B/s，1.3 GB 级的 Flink 依赖会
    # 跑 1.5 小时后在 icu4j 上断流。默认改走华为云 Maven 镜像；可用
    # PERF_MAVEN_MIRROR="" 关闭，或显式指定别的镜像。
    mirror_url = os.environ.get(
        "PERF_MAVEN_MIRROR", "https://repo.huaweicloud.com/repository/maven"
    ).strip()
    if mirror_url:
        mirrors = ET.SubElement(root, "mirrors")
        mirror = ET.SubElement(mirrors, "mirror")
        ET.SubElement(mirror, "id").text = "boostkit-central-mirror"
        ET.SubElement(mirror, "mirrorOf").text = "central"
        ET.SubElement(mirror, "url").text = mirror_url
    proxy_url = os.environ.get("PERF_PROXY", "")
    if proxy_url:
        parsed = urlsplit(proxy_url)
        if parsed.scheme not in {"http", "https"} or not parsed.hostname or not parsed.port:
            raise SystemExit("PERF_PROXY must be an HTTP(S) URL with a host and port")
        proxies = ET.SubElement(root, "proxies")
        for protocol in ("http", "https"):
            proxy = ET.SubElement(proxies, "proxy")
            for key, value in (
                ("id", f"boostkit-{protocol}"),
                ("active", "true"),
                ("protocol", protocol),
                ("host", parsed.hostname),
                ("port", str(parsed.port)),
            ):
                ET.SubElement(proxy, key).text = value
            if parsed.username is not None:
                ET.SubElement(proxy, "username").text = unquote(parsed.username)
            if parsed.password is not None:
                ET.SubElement(proxy, "password").text = unquote(parsed.password)
            ET.SubElement(proxy, "nonProxyHosts").text = "localhost|127.0.0.1"
    target.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(root).write(target, encoding="utf-8", xml_declaration=True)
    target.chmod(0o600)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
