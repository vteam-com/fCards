#!/bin/sh
set -eu

# Text style policy: UI text uses the five shapes and four colors of
# lib/models/app/text_shape.dart through the semantic widgets in
# lib/widgets/helpers/app_text.dart (TextHero, TextTitle, TextSubtitle,
# TextLabel, TextBody) or appTextStyle(). Only the text system itself and the
# card artwork, which draws on white card faces, may build their own styles.

PROJECT_ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT"

ALLOWED='^lib/(models/app/text_shape\.dart|widgets/cards/|gen/)'

if command -v rg >/dev/null 2>&1; then
  style_lines=$(rg -n --glob '*.dart' '(^|[^A-Za-z_])TextStyle\(|fontSize\s*:|fontWeight\s*:' lib || true)
else
  style_lines=$(grep -RInE --include='*.dart' '(^|[^A-Za-z_])TextStyle\(|fontSize[[:space:]]*:|fontWeight[[:space:]]*:' lib || true)
fi

if [ -z "$style_lines" ]; then
  exit 0
fi

violations=$(printf '%s\n' "$style_lines" |
  grep -vE "$ALLOWED" |
  grep -vE ':[0-9]+:[[:space:]]*(//|/\*|\*)' || true)

if [ -n "$violations" ]; then
  cat <<'EOF'
ERROR: Found TextStyle, fontSize or fontWeight outside the text system.
Use TextHero, TextTitle, TextSubtitle, TextLabel or TextBody with a
TextColor, or appTextStyle(context, shape, color: ...) where a style is needed.
EOF
  printf '%s\n' "$violations"
  exit 1
fi
