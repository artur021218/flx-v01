import yaml

with open(
    'D:/apps/app_lang/anotacoes/MPV/MVP-0.1/.github/workflows/ci.yml',
    encoding='utf-8',
) as f:
    doc = yaml.safe_load(f)

assert doc['name'].startswith('CI'), 'name'
jobs = doc['jobs']
assert 'backend-quality-gate' in jobs and 'mobile-quality-gate' in jobs, 'jobs'
print('YAML_OK jobs=' + ','.join(jobs.keys()))