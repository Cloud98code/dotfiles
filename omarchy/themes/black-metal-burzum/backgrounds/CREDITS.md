# Wallpaper credits

All images come from Wikimedia Commons. Each one was converted to grayscale,
cropped to 16:9 and downscaled to 3840x2160 (4K) from a 4600-8000px original,
so they stay sharp and grain-free on any screen up to 4K.

| File | Original | Author | License |
|------|----------|--------|---------|
| `1-mount-shasta.jpg` | [North face of Mount Shasta at sunset](https://commons.wikimedia.org/wiki/File:North_face_of_Mount_Shasta_at_sunset-2175.jpg) | Frank Schulenburg | CC BY-SA 4.0 |
| `2-saturn-farewell.jpg` | [PIA17218 – A Farewell to Saturn](https://commons.wikimedia.org/wiki/File:PIA17218_%E2%80%93_A_Farewell_to_Saturn,_Brightened_Version.jpg) | NASA / JPL-Caltech / Space Science Institute | Public domain |
| `3-kearny-generating-station.jpg` | [Kearny Generating Station](https://commons.wikimedia.org/wiki/File:Kearny_Generating_Station_September_2020_BW.jpg) | King of Hearts | CC BY-SA 4.0 |
| `4-mount-rainier.jpg` | [Rainier aerial, west face](https://commons.wikimedia.org/wiki/File:Rainier_Aerial_West_Close_Washington_Mar23_R16_07149.jpg) | Timothy A. Gonsalves | CC BY-SA 4.0 |
| `5-saturn-backlit.jpg` | [Backlit Saturn from Cassini](https://commons.wikimedia.org/wiki/File:Backlit_Saturn_from_Cassini_Orbiter_2007_May_9.jpg) | NASA / JPL / Space Science Institute | Public domain |
| `6-duisburg-blast-furnace.jpg` | [Landschaftspark Duisburg-Nord, view from blast furnace 5](https://commons.wikimedia.org/wiki/File:Duisburg,_Landschaftspark_Duisburg-Nord,_Hochofen_5,_Ausblick_--_2024_--_4241.jpg) | Dietmar Rabich | CC BY-SA 4.0 |
| `7-antwerp-central-station.jpg` | [Antwerp Central Station](https://commons.wikimedia.org/wiki/File:Antwerp_Central_Station_full_size.jpg) | Laurent-Jonathan Meyvaert | CC BY-SA 3.0 |

The CC BY-SA images are modified (grayscale, cropped, resized, tone
adjusted). These derivatives are shared under the same license as their
original (CC BY-SA 4.0, or 3.0 for the Antwerp photo).

Processing (ImageMagick 7):

```sh
magick in.jpg -colorspace Gray \
  -crop "%[fx:min(w,h*16/9)]x%[fx:min(h,w*9/16)]+%[fx:(w-min(w,h*16/9))*H]+%[fx:(h-min(h,w*9/16))*V]" +repage \
  -filter Lanczos -resize 3840x2160! -level 0%,100%,GAMMA +level 0%,WHITE% -quality 92 out.jpg
```

| File | H | V | GAMMA | WHITE |
|------|---|---|-------|-------|
| 1-mount-shasta | 0.5 | 0.5 | 0.9 | 88 |
| 2-saturn-farewell | 0.5 | 0.5 | 1.0 | 88 |
| 3-kearny-generating-station | 0.5 | 0.5 | 0.9 | 85 |
| 4-mount-rainier | 0.5 | 0.4 | 0.75 | 80 |
| 5-saturn-backlit | 0.5 | 0.5 | 1.0 | 88 |
| 6-duisburg-blast-furnace | 0.5 | 0.6 | 0.9 | 88 |
| 7-antwerp-central-station | 0.5 | 0.5 | 0.85 | 85 |

`H`/`V` (0 to 1) choose which part of the photo the crop keeps. `GAMMA` below 1
darkens the midtones, and `WHITE` caps the brightest value so the wallpaper
never glares.
