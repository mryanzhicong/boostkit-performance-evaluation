from pathlib import Path
import hashlib
import json
import subprocess
import sys
import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'spark/scripts'))
from extension import Extension
from types import SimpleNamespace

def test_document_profile_and_sql_command(monkeypatch, tmp_path):
    monkeypatch.setenv('PERF_ADAPTER_DIR', str(ROOT))
    cfg = json.loads((ROOT / 'profile.json').read_text())
    r = SimpleNamespace(work=tmp_path, env={}, paths={'application_java': '/private/java17'})
    e = Extension(r)
    args = e.sql_args()
    assert e.scale == 100 and e.source_db.endswith('_decimal_orc_100')
    assert args[args.index('--num-executors')+1] == str(cfg['resources']['requested_executors'])
    assert args[args.index('--executor-memory')+1] == cfg['resources']['executor_memory']
    assert cfg['spark_version'] == '3.5.2'
    assert cfg['resources']['driver_memory'] == '20G'
    assert cfg['spark_conf'].get('spark.shuffle.manager', '').endswith('CelebornShuffleManager') if cfg['name']=='celeborn' else True

def test_asset_lock_has_complete_digests():
    specs = json.loads((ROOT / 'assets.json').read_text())
    entries = []
    for item in specs.values():
        entries.extend([item] if 'filename' in item else list(item.values()))
    assert entries
    for item in entries:
        assert len(item['digest']) == hashlib.new(item['algorithm']).digest_size*2
        assert not Path(item['filename']).is_absolute() and '..' not in Path(item['filename']).parts
        assert not any(bad in item['filename'] for bad in ('_bak', 'runerror', '_slow'))
    # The Bolt bundle is published per machine; both supported machines are pinned.
    assert set(specs['bundle']) == {'aarch64', 'x86_64'}

def test_entry_usage_does_not_start_services():
    p = subprocess.run(['bash', str(ROOT / (ROOT.name+'_test.sh')), '--help'], capture_output=True, text=True)
    assert p.returncode == 0 and 'Usage:' in p.stdout

def test_shell_syntax():
    for script in ROOT.rglob('*.sh'):
        subprocess.run(['bash', '-n', str(script)], check=True)


def test_effective_configuration_has_no_unexpanded_paths(monkeypatch, tmp_path):
    monkeypatch.setenv('PERF_ADAPTER_DIR', str(ROOT))
    cfg = json.loads((ROOT / 'profile.json').read_text())
    hadoop = tmp_path / 'hadoop/etc/hadoop'
    hadoop.mkdir(parents=True)
    (hadoop / 'core-site.xml').write_text('<configuration/>')
    (tmp_path / 'celeborn/conf').mkdir(parents=True)
    r = SimpleNamespace(work=tmp_path, env={}, paths={'application_java':'/private/java17',
        'hadoop':str(tmp_path/'hadoop'), 'spark':str(tmp_path/'spark'),
        'celeborn':str(tmp_path/'celeborn'), 'java':'/private/java8'}, logs=tmp_path/'logs')
    e = Extension(r)
    actual = e.configure({'spark.sql.shuffle.partitions':'960', 'spark.default.parallelism':'960'})
    expected = {'bolt': ('23g','144'), 'celeborn': ('23g','960'), 'hudi': ('32g','100'),
                'iceberg': ('23g','800'), 'velox': ('5g','960')}[ROOT.name]
    assert e.resources['executor_memory'] == expected[0]
    assert actual['spark.sql.shuffle.partitions'] == expected[1]
    assert not any('${' in v for v in actual.values())
    assert actual['spark.sql.warehouse.dir'].startswith('hdfs://server1:9000/')
    if ROOT.name in ('bolt','velox'):
        assert actual['spark.gluten.loadLibFromJar'] == 'false'
        assert actual['spark.memory.offHeap.size'] == '35g'
        assert actual['spark.gluten.sql.columnar.backend.lib'] == ROOT.name

def test_optimized_variant_fails_before_services():
    import os
    adapter = ROOT / 'scripts/adapter.sh'
    p = subprocess.run(['bash','-c',f'source "{adapter}"; configure_runtime_paths'],
        env=os.environ | {'EXPECTED_ARCH':'aarch64','PERF_VARIANT':'optimized'}, capture_output=True, text=True)
    assert p.returncode == 10

def test_prewarm_seeds_verified_local_sources(tmp_path):
    sys.path.insert(0, str(ROOT / 'scripts'))
    import prewarm_sources as prewarm

    payload = b'fmt-9.0.0-source-archive'
    digest = hashlib.sha256(payload).hexdigest()
    local = tmp_path / 'local'
    local.mkdir()
    (local / digest).write_bytes(payload)
    cache = tmp_path / 'cache'
    cache.mkdir()
    (cache / f'{digest}.dirty').write_text('')

    assert prewarm.seed_from_local(cache, local, {digest: ['https://example.invalid']}) == 1
    assert (cache / digest).read_bytes() == payload
    assert not (cache / f'{digest}.dirty').exists()
    # Already seeded archives are left alone, tampered ones are refused.
    assert prewarm.seed_from_local(cache, local, {digest: []}) == 0
    tampered = hashlib.sha256(b'other').hexdigest()
    (local / tampered).write_bytes(b'tampered')
    assert prewarm.seed_from_local(cache, local, {tampered: []}) == 0
    assert not (cache / tampered).exists()

def test_install_libhdfs_uses_staged_asset(monkeypatch, tmp_path):
    monkeypatch.setenv('PERF_ADAPTER_DIR', str(ROOT))
    hadoop = tmp_path / 'hadoop'
    (hadoop / 'lib/native').mkdir(parents=True)
    cache = tmp_path / 'packages'
    (cache / 'native').mkdir(parents=True)
    payload = b'\x7fELF-libhdfs-placeholder'
    (cache / 'native/libhdfs.so.0.0.0').write_bytes(payload)
    monkeypatch.setenv('PERF_ASSET_DIR', str(cache))
    r = SimpleNamespace(work=tmp_path, env={},
                        paths={'hadoop': str(hadoop), 'application_java': '/private/java17'})
    e = Extension(r)
    e.install_libhdfs(r)
    native = hadoop / 'lib/native'
    assert (native / 'libhdfs.so.0.0.0').read_bytes() == payload
    assert (native / 'libhdfs.so').is_symlink()
    # A second call is a no-op and must not replace the installed library.
    (cache / 'native/libhdfs.so.0.0.0').write_bytes(b'other')
    e.install_libhdfs(r)
    assert (native / 'libhdfs.so.0.0.0').read_bytes() == payload

def test_verify_engine_disables_aqe_for_the_smoke_query(monkeypatch, tmp_path):
    monkeypatch.setenv('PERF_ADAPTER_DIR', str(ROOT))
    seen = {}

    class Runner:
        work = tmp_path
        env = {}
        paths = {'application_java': '/private/java17'}

        def run(self, args, log, **kwargs):
            seen['args'] = args
            seen['log'] = log
            return "(1) FileSourceScanExecTransformer orc\n(2) FlushableHashAggregateExecTransformer\n"

    Extension(Runner()).verify_engine()
    assert seen['log'] == 'engine-verification.log'
    args = seen['args']
    assert 'spark.sql.adaptive.enabled=false' in args
    assert args[args.index('spark.sql.adaptive.enabled=false') - 1] == '--conf'

def test_corrected_query_rewrites_only_the_executed_copy(tmp_path):
    sys.path.insert(0, str(ROOT.parent / 'spark/scripts'))
    import runtime

    folder = tmp_path / 'queries'
    folder.mkdir()
    original = 'order by\n  c_last_review_date,\n  ctr_total_return\n'
    (folder / 'q30.sql').write_text(original)
    (folder / 'q1.sql').write_text('select 1\n')

    executed = runtime.corrected_query(folder, 'q30.sql', tmp_path / 'overrides')
    assert executed != folder / 'q30.sql'
    assert 'c_last_review_date_sk' in executed.read_text()
    assert (folder / 'q30.sql').read_text() == original
    # Queries without a correction are executed straight from the frozen folder.
    assert runtime.corrected_query(folder, 'q1.sql', tmp_path / 'overrides') == folder / 'q1.sql'


def test_offline_asset_checker_classifies_entries(tmp_path):
    sys.path.insert(0, str(ROOT / 'scripts'))
    import check_offline_assets as checker

    payload = b'pinned-package'
    (tmp_path / 'pkg.bin').write_bytes(payload)
    digest = hashlib.sha256(payload).hexdigest()
    asset = checker.Asset('pkg.bin', 'sha256', digest, ('aarch64',), 'https://example.invalid/pkg.bin')
    found = checker.record_for('bolt', asset, tmp_path, 'aarch64')
    assert found['status'] == 'ok' and found['actual'] == digest
    assert checker.record_for('bolt', asset, tmp_path, 'x86_64')['status'] == 'skipped'
    assert checker.record_for('bolt', asset, tmp_path / 'absent', 'aarch64')['status'] == 'missing'
    wrong = checker.Asset('pkg.bin', 'sha256', '0' * 64, ('aarch64',))
    assert checker.record_for('bolt', wrong, tmp_path, 'aarch64')['status'] == 'mismatch'
    exists_only = checker.Asset('pkg.bin', None, None, ('aarch64',))
    assert checker.record_for('bolt', exists_only, tmp_path, 'aarch64')['status'] == 'ok'


def test_offline_asset_checker_validates_conan_source_names(tmp_path):
    sys.path.insert(0, str(ROOT / 'scripts'))
    import check_offline_assets as checker

    digest = hashlib.sha256(b'source').hexdigest()
    sources = tmp_path / 'conan-sources'
    sources.mkdir()
    (sources / digest).write_bytes(b'source')
    assert checker.conan_records(tmp_path, 'aarch64')[0]['status'] == 'ok'
    (sources / 'not-a-digest').write_bytes(b'x')
    records = checker.conan_records(tmp_path, 'aarch64')
    assert [r['status'] for r in records if r['name'] != 'conan-sources'] == ['mismatch']
    assert checker.conan_records(tmp_path, 'x86_64')[0]['status'] == 'ok'
    assert checker.conan_records(tmp_path / 'absent', 'x86_64')[0]['status'] == 'missing'


def test_offline_asset_checker_json_and_exit_code(tmp_path):
    script = ROOT / 'scripts/check_offline_assets.py'
    done = subprocess.run(
        [sys.executable, str(script), '--arch', 'aarch64', '--json',
         '--asset-dir', str(tmp_path / 'bolt'), '--spark-packages', str(tmp_path / 'spark')],
        capture_output=True, text=True)
    assert done.returncode == 1
    report = json.loads(done.stdout)
    assert report['ok'] is False and report['problems'] > 0
    assert all(item['status'] in ('missing', 'skipped') for item in report['items'])
