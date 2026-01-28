library(tidyverse)
library(sf)
library(terra)
library(arcpullr)
library(mapedit)

rm(list=ls())
shape_to_download <-
  mapedit::drawFeatures() %>%
  .[1] %>% st_transform(4326)

lidar.url <- tibble()

for (i in seq(2,14)) {
    lidar.url <- get_layer_by_poly(str_c('https://elevation.its.ny.gov/arcgis/rest/services/Dem_Indexes/MapServer/',i),
                                   shape_to_download, sp_rel='intersects') %>% st_drop_geometry()   %>% bind_rows(lidar.url)
}

lidar.url.filtered <- lidar.url #%>% filter(YEAR == 2019)

str_c('echo "',
  paste(lidar.url.filtered$DIRECT_DL, collapse=' '),
  '" | xargs -I {} -d \' \'  -P 4 wget2 -c {}') -> out

str_c(out, ';gdalbuildvrt out.vrt *.tif') -> out

cat(out)
clipr::write_clip(out)


