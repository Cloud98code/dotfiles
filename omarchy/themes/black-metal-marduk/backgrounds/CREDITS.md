# Wallpaper credits

All four images are in the **public domain** (works of the U.S. federal
government) and were taken from Wikimedia Commons. Each was converted to
grayscale, cropped to 16:9, scaled to 2560x1440 and had its highlights
compressed so nothing on the desktop glares.

| File | Original | Author |
|------|----------|--------|
| `1-mount-moran.jpg` | [Mount Moran, Grand Teton National Park](https://commons.wikimedia.org/wiki/File:Grand_Teton_Aag05.jpg) | Ansel Adams, 1942 (U.S. National Archives) |
| `2-earthrise.jpg` | [Earthrise (Apollo 8)](https://commons.wikimedia.org/wiki/File:NASA-Apollo8-Dec24-Earthrise.jpg) | William Anders / NASA, 1968 |
| `3-tetons-snake-river.jpg` | [The Tetons and the Snake River](https://commons.wikimedia.org/wiki/File:Adams_The_Tetons_and_the_Snake_River.jpg) | Ansel Adams, 1942 (U.S. National Archives) |
| `4-boulder-dam.jpg` | [Boulder Dam](https://commons.wikimedia.org/wiki/File:Ansel_Adams_-_National_Archives_79-AAB-01.jpg) | Ansel Adams, 1941 (U.S. National Archives) |

Processing (ImageMagick 7), for reference:

```sh
magick in.jpg -shave 2%x2% -colorspace Gray \
  -gravity northwest -crop "%[fx:w]x%[fx:w*9/16]+0+%[fx:(h-w*9/16)*ANCHOR]" +repage \
  -resize 2560x1440^ -gravity center -extent 2560x1440 \
  -level 0%,100%,0.9 +level 0%,82% -quality 92 out.jpg
```

`ANCHOR` (0 = top, 1 = bottom) picks which band of the photo is kept.
The dam image uses `-level 0%,100%,0.8 +level 0%,70%` to tame the concrete.
