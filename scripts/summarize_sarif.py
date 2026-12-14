import json, sys
for path in sys.argv[1:]:
    d = json.load(open(path))
    res = d['runs'][0]['results']
    print(path, '->', len(res), 'findings')
    for r in res:
        loc = r['locations'][0]['physicalLocation']
        print('   ', r['ruleId'], '|', loc['artifactLocation']['uri'], 'line', loc['region']['startLine'])
