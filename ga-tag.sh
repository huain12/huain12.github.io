#!/bin/bash
set -u
export GA_ID="G-EQZFM4MF0B"
cat > /tmp/inject.pl <<'PERL'
my $f = $ARGV[0];
my $id = $ENV{GA_ID};
open(my $in, '<', $f) or exit 0;
local $/;
my $c = <$in>;
close $in;
exit 0 if !defined $c || index($c, $id) >= 0;
my $s = "<!-- Google tag (gtag.js) -->\n<script async src=\"https://www.googletagmanager.com/gtag/js?id=$id\"></script>\n<script>window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}gtag('js',new Date());gtag('config','$id');</script>\n";
if ($c =~ s/(<head[^>]*>)/$1\n$s/i) {}
elsif ($c =~ s/(<html[^>]*>)/$1\n<head>\n$s<\/head>/i) {}
else { exit 0; }
open(my $out, '>', $f) or exit 0;
print $out $c;
close $out;
PERL
REPOS="ai-prompt-structurer ai-tools-hub all-tools birthday-card-maker bold-text-generator calculator-hub ebook-creator ecard-maker fancy-text-generator fix-mistake free-tools grainy gta6website husain-digital name-generator passport-photo-maker pixel-arcade play-arcade signature-generator trending-songs url-shortener vice-city-ride webstudio27 winter-wonderland wordguess huain12.github.io"
ROOT="$PWD"
mkdir -p /tmp/ga
for r in $REPOS; do
  if [ "$r" = "huain12.github.io" ]; then dir="$ROOT"; else dir="/tmp/ga/$r"; rm -rf "$dir"; git clone -q --depth 1 "https://github.com/huain12/$r.git" "$dir" || { echo "FAIL $r clone"; continue; }; fi
  cd "$dir" || continue
  find . -path ./.git -prune -o -type f -name '*.html' -print0 | while IFS= read -r -d '' f; do perl /tmp/inject.pl "$f"; done
  if git diff --quiet; then echo "NOCHANGE $r"; else git add -A -- '*.html' && git -c user.name=huain12 -c user.email=huain12@users.noreply.github.com commit -q -m "Add Google Analytics gtag ($GA_ID)" && git push -q origin HEAD && echo "PUSHED $r" || echo "FAIL $r push"; fi
done
echo "ALLDONE"
