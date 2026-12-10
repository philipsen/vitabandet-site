#!/data/data/com.termux/files/usr/bin/bash
set -e

if [ -z "$1" ]; then
  echo "Usage: ./day.sh 1 \"Klacken\" [2027-02-05]"
  exit 1
fi

DAY_NUM=$(printf "%02d" "$1")
DAY_INT="$1"
TITLE="${2:-Route}"
DATE="${3:-$(date +%Y-%m-%d)}"
POST_DIR="content/posts/${DATE}-day-${DAY_NUM}"

mkdir -p "$POST_DIR"

# 1. Move GPX from inbox into the page bundle as day.gpx
GPX_FILE=$(find inbox -maxdepth 1 -iname "*.gpx" | head -n 1)
if [ -n "$GPX_FILE" ]; then
  mv "$GPX_FILE" "$POST_DIR/day.gpx"
  MAP_LINE='{{< gpx-map file="day.gpx" >}}'
  echo "✓ Added $POST_DIR/day.gpx"
else
  MAP_LINE='<!-- Uncomment when day.gpx is in this folder: {{< gpx-map file="day.gpx" >}} -->'
fi

# 2. Compress & move photos from inbox directly into the page bundle
COUNT=1
IMG_MD=""
shopt -s nullglob nocaseglob
for img in inbox/*.{jpg,jpeg,png}; do
  OUT_NAME="photo-$(printf "%02d" $COUNT).jpg"
  magick "$img" -auto-orient -resize "1200x1200>" -strip -quality 80 "$POST_DIR/$OUT_NAME"
  IMG_MD="${IMG_MD}\n![Day ${DAY_INT} photo ${COUNT}](${OUT_NAME})\n"
  rm "$img"
  COUNT=$((COUNT + 1))
done
echo "✓ Compressed $((COUNT - 1)) images into $POST_DIR/"

# 3. Generate index.md matching your repo template
cat <<EOM > "$POST_DIR/index.md"
---
title: "Day ${DAY_INT} — ${TITLE}"
date: ${DATE}
draft: false
---

**Planned:** ${TITLE} ·  km  
**Actual:**  
**Weather:**  

${MAP_LINE}

What happened today.
$(echo -e "$IMG_MD")
EOM

echo "✓ Created $POST_DIR/index.md"
