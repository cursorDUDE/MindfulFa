"""Release guard: compare the Persian resources with the English templates."""
from pathlib import Path
import json, re, xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]

def arb(lang):
    data = json.loads((root / ('lib/l10n/app_%s.arb' % lang)).read_text())
    return {k: v for k,v in data.items() if not k.startswith('@')}

def resources(locale):
    file = root / ('android/app/src/main/res/values%s/strings.xml' % locale)
    return {node.attrib['name']: ''.join(node.itertext()) for node in ET.parse(file).findall('string')}


def check(source, translation, pattern):
    problems = []
    for k, message in source.items():
        actual = translation.get(k,'')
        if not actual.strip(): problems.append((k, 'missing'))
        elif set(re.findall(pattern, message)) != set(re.findall(pattern, actual)):
            problems.append((k, 'substitutions differ', re.findall(pattern,message), re.findall(pattern,actual)))
    if problems: raise ValueError(problems)
    print('OK:',len(source),'keys, nonempty and substitutions match')

check(arb('en'),arb('fa'),r'\{(\w+)\s*[,}]')
for lang in ('-fa','-fa-rIR'):
    check(resources(''),resources(lang),r'%(?:\d+\$)?[sdf]')
    assert resources(lang)['app_name']=='MindfulFa'
assert resources('-fa') == resources('-fa-rIR')
print('OK: fa and fa-IR match')

# Both front ends show the same edition footer.
assert arb('fa')['edition_footer'] == resources('-fa')['edition_footer'] == 'ساخته‌شده با ❤️'
assert arb('en')['edition_footer'] == resources('')['edition_footer'] == 'Made with ❤️'
assert all(re.search('[آ-ی]', v) for k, v in resources('-fa').items() if k not in ('app_name', 'edition_footer')) \
    and re.search('[آ-ی]', resources('-fa')['edition_footer'])
print('OK: footer and Persian Android messages')
