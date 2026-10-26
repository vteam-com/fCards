#!/bin/sh
set -eu

# UI consistency policy.
#
# Text: UI text uses the five shapes and four colors of
# lib/models/app/text_shape.dart through the semantic widgets in
# lib/widgets/text/app_text.dart (TextHero, TextTitle, TextSubtitle,
# TextLabel, TextBody) or appTextStyle(). Only the text system itself and the
# card artwork, which draws on white card faces, may build their own styles.
#
# Dividers: every divider is an AppDivider
# (lib/widgets/helpers/app_divider.dart), so they all look the same.

PROJECT_ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT"

COMMENT_LINE=':[0-9]+:[[:space:]]*(//|/\*|\*)'
failed=0

# Prints the lines of lib/**/*.dart matching the extended regex $1.
find_lines() {
  grep -RInE --include='*.dart' "$1" lib || true
}

style_violations=$(find_lines '(^|[^A-Za-z_])TextStyle\(|fontSize[[:space:]]*:|fontWeight[[:space:]]*:' |
  grep -vE '^lib/(models/app/text_shape\.dart|widgets/cards/|gen/)' |
  grep -vE "$COMMENT_LINE" || true)

if [ -n "$style_violations" ]; then
  cat <<'EOF'
ERROR: Found TextStyle, fontSize or fontWeight outside the text system.
Use TextHero, TextTitle, TextSubtitle, TextLabel or TextBody with a
TextColor, or appTextStyle(context, shape, color: ...) where a style is needed.
EOF
  printf '%s\n' "$style_violations"
  failed=1
fi

divider_violations=$(find_lines '(^|[^A-Za-z_])(Vertical)?Divider\(' |
  grep -vE '^lib/(widgets/helpers/app_divider\.dart|gen/)' |
  grep -vE "$COMMENT_LINE" || true)

if [ -n "$divider_violations" ]; then
  cat <<'EOF'
ERROR: Found a raw Divider. Use AppDivider so every divider looks the same.
EOF
  printf '%s\n' "$divider_violations"
  failed=1
fi

exit "$failed"
