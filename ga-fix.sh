#!/bin/bash
set -u
export GA_ID="G-EQZFM4MF0B"
# bold-text-generator: append gtag injection to generate.py
cd /tmp/ga/bold-text-generator
if ! grep -q "$GA_ID" generate.py; then
cat >> generate.py <<'PY'

# Google Analytics gtag injection
import pathlib as _pl, re as _re
_GA = '<!-- Google tag (gtag.js) --><script async src="https://www.googletagmanager.com/gtag/js?id=G-EQZFM4MF0B"></script><script>window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}gtag(\'js\',new Date());gtag(\'config\',\'G-EQZFM4MF0B\');</script>'
for _p in _pl.Path('_site').rglob('*.html'):
    _c = _p.read_text(errors='ignore')
    if 'G-EQZFM4MF0B' not in _c:
        _n = _re.sub(r'(<head[^>]*>)', lambda m: m.group(1) + '\n' + _GA, _c, count=1, flags=_re.I)
        if _n != _c:
            _p.write_text(_n)
PY
fi
git add generate.py && git -c user.name=huain12 -c user.email=huain12@users.noreply.github.com commit -q -m "Add Google Analytics gtag ($GA_ID)" && git push -q origin HEAD && echo "PUSHED bold-text-generator" || echo "FAIL bold-text-generator"
# zip-based sites
for pair in "husain-digital-services:husain-digital-services.zip" "winter-decor:winter-decor-site.zip"; do
  r="${pair%%:*}"; z="${pair##*:}"
  rm -rf "/tmp/fix-$r"; mkdir -p "/tmp/fix-$r"
  unzip -q -o "/tmp/ga/$r/$z" -d "/tmp/fix-$r" || { echo "FAIL $r unzip"; continue; }
  find "/tmp/fix-$r" -type f -name '*.html' -print0 | while IFS= read -r -d '' f; do perl /tmp/inject.pl "$f"; done
  grep -rl "$GA_ID" "/tmp/fix-$r" | head -3
  (cd "/tmp/fix-$r" && zip -qr "/tmp/$z" .)
  cp "/tmp/$z" "/tmp/ga/$r/$z"
  cd "/tmp/ga/$r"
  git add "$z" && git -c user.name=huain12 -c user.email=huain12@users.noreply.github.com commit -q -m "Add Google Analytics gtag ($GA_ID)" && git push -q origin HEAD && echo "PUSHED $r" || echo "FAIL $r"
done
echo FIXDONE
