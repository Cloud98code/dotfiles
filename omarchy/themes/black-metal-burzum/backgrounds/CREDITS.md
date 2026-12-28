# Wallpaper credits

All images come from Wikimedia Commons. Each one was converted to grayscale,
cropped to 16:9 and downscaled to 3840x2160 (4K) from a 4600-8000px original,
so they stay sharp and grain-free on any screen up to 4K.

| File | Original | Author | License |
|------|----------|--------|---------|
| `1-mount-shasta.jpg` | [North face of Mount Shasta at sunset](https://commons.wikimedia.org/wiki/File:North_face_of_Mount_Shasta_at_sunset-2175.jpg) | Frank Schulenburg | CC BY-SA 4.0 |
| `2-saturn-farewell.jpg` | [PIA17218 – A Farewell to Saturn](https://commons.wikimedia.org/wiki/File:PIA17218_%E2%80%93_A_Farewell_to_Saturn,_Brightened_Version.jpg) | NASA / JPL-Caltech / Space Science Institute | Public domain |
| `3-crossness-pumping-station.jpg` | [Cast-iron arcades and columns, Crossness Pumping Station](https://commons.wikimedia.org/wiki/File:Cast-iron_arcades_columns_Crossness_Pumping_Station_London_England_01.jpg) | Acabashi | CC BY-SA 4.0 |
| `4-mount-rainier.jpg` | [Rainier aerial, west face](https://commons.wikimedia.org/wiki/File:Rainier_Aerial_West_Close_Washington_Mar23_R16_07149.jpg) | Timothy A. Gonsalves | CC BY-SA 4.0 |
| `5-saturn-backlit.jpg` | [Backlit Saturn from Cassini](https://commons.wikimedia.org/wiki/File:Backlit_Saturn_from_Cassini_Orbiter_2007_May_9.jpg) | NASA / JPL / Space Science Institute | Public domain |
| `6-abbey-mills-pumping-station.jpg` | [Abbey Mills Pumping Station, roof detail](https://commons.wikimedia.org/wiki/File:Abbey_Mills_Pumping_Station_Roof_Detail_IMG7659-61_Edit.jpg) | Nathusius2 | CC BY-SA 4.0 |
| `7-antwerp-central-station.jpg` | [Antwerp Central Station](https://commons.wikimedia.org/wiki/File:Antwerp_Central_Station_full_size.jpg) | Laurent-Jonathan Meyvaert | CC BY-SA 3.0 |
| `8-antwerp-central-ceiling.jpg` | [Antwerpen-Centraal, main hall ceiling](https://commons.wikimedia.org/wiki/File:Antwerp,_BE_(DSC_0192)_Antwerpen-Centraal_railway_station_main_hall_ceiling.jpg) | Trougnouf | CC BY 4.0 |

The CC BY and CC BY-SA images are modified (grayscale, cropped, resized,
tone adjusted). Each derivative is shared under the same license as its
original.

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
| 3-crossness-pumping-station | 0.5 | 0.5 | 0.9 | 85 |
| 4-mount-rainier | 0.5 | 0.4 | 0.75 | 80 |
| 5-saturn-backlit | 0.5 | 0.5 | 1.0 | 88 |
| 6-abbey-mills-pumping-station | 0.5 | 0.5 | 0.75 | 78 |
| 7-antwerp-central-station | 0.5 | 0.5 | 0.85 | 85 |
| 8-antwerp-central-ceiling | 0.5 | 0.5 | 0.85 | 82 |

`H`/`V` (0 to 1) choose which part of the photo the crop keeps. `GAMMA` below 1
darkens the midtones, and `WHITE` caps the brightest value so the wallpaper
never glares.
