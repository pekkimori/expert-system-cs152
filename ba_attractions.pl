:- encoding(utf8).

% Buenos Aires Attractions KB, 64 workbook rows
% Source snapshot: 2026-12-13. Each venue's URLs and source text are in evidence/5.
% regular_hours(Id, Days, Season, Opens, LastEntry, Closes): local minutes from midnight.
% Day value holiday is selected through holiday_policy/2, independently of weekday.
% price(Id, ars_centavos(Resident, Visitor)) or price(Id, varies/unverified).
% price_override(Id, CalendarCondition, ResidentCentavos, VisitorCentavos).
% closed_on/2 and special_close/4 override ordinary hours. visit_check/2 carries
% conditions whose current state must be checked (weather, booking, changes, etc.).
% For mixed places, venue/10 describes the workbook's default visit.
% routing_point(Id, East, North, Anchor) uses metre-based GKBA coordinates
% resolved from public entrances/intersections by the Buenos Aires USIG geocoder.
% The 08:00–18:00 windows for Caminito and Monumento de los Españoles
% are conservative sightseeing windows for ungated sites, not operating hours.


venue(esma_museum, "Museo Sitio de Memoria ESMA", "Núñez", "Av. del Libertador 8151", [history_architecture], indoor, 90, 120, none, 4.7).
venue(museo_malvinas, "Museo Malvinas e Islas del Atlántico Sur", "Núñez", "Santiago de Calzadilla 1301", [history_architecture], indoor, 60, 90, none, 4.6).
venue(parque_saavedra, "Parque Saavedra", "Saavedra", "García del Río and Pinto", [park_nature], outdoor, 30, 60, none, 4.6).
venue(lago_regatas, "Lago de Regatas", "Palermo", "Av. Ernesto Tornquist 80, near Av. de los Ombúes", [park_nature], outdoor, 30, 60, none, 4.7).
venue(costanera_norte, "Costanera Norte", "Palermo–Belgrano waterfront", "Av. Costanera Rafael Obligado. Routing anchor: Parque Costero, 6551.", [park_nature, food_culture], outdoor, 45, 90, none, 4.6).
venue(costa_salguero, "Centro Costa Salguero", "Palermo", "Av. Costanera Rafael Obligado and Jerónimo Salguero", [events], indoor, 90, 180, depends, 4.4).
venue(esma_campus, "Espacio Memoria y Derechos Humanos (ex ESMA)", "Núñez", "Av. del Libertador 8151", [history_architecture], mixed, 45, 90, none, 4.5).
venue(tierra_santa, "Tierra Santa (Holy Land)", "Belgrano waterfront", "Av. Costanera Rafael Obligado 5790", [history_architecture, performing_arts], mixed, 120, 180, required, 4.5).
venue(estadio_monumental, "Estadio Mâs Monumental", "Belgrano", "Av. Figueroa Alcorta 7597", [sports, history_architecture], mixed, 60, 120, required, 4.7).
venue(plaza_irlanda, "Plaza Irlanda", "Caballito", "Av. Gaona and Donato Álvarez", [park_nature], outdoor, 25, 45, none, 4.5).
venue(parque_rivadavia, "Parque Rivadavia", "Caballito", "Av. Rivadavia and Beauchef", [park_nature, market_shopping], outdoor, 30, 60, none, 4.4).
venue(parque_patricios, "Parque Patricios", "Parque Patricios", "Av. Caseros and Monteagudo", [park_nature], outdoor, 25, 50, none, 4.5).
venue(museo_moderno, "Museo Moderno", "San Telmo", "Av. San Juan 350", [museum_art], indoor, 60, 90, depends, 4.5).
venue(centro_cultural_san_martin, "Centro Cultural San Martín", "San Nicolás", "Sarmiento 1551", [museum_art, performing_arts], indoor, 60, 120, depends, 4.4).
venue(konex, "Ciudad Cultural Konex", "Balvanera", "Sarmiento 3131", [performing_arts], mixed, 90, 150, required, 4.6).
venue(alto_palermo, "Alto Palermo", "Palermo", "Av. Santa Fe 3253", [market_shopping, food_culture], indoor, 45, 90, none, 4.3).
venue(arte_decorativo, "Museo Nacional de Arte Decorativo", "Palermo", "Av. del Libertador 1902", [museum_art, history_architecture], indoor, 60, 90, none, 4.7).
venue(parque_las_heras, "Parque Las Heras", "Palermo", "Av. Las Heras and Av. Coronel Díaz", [park_nature], outdoor, 25, 45, none, 4.6).
venue(plaza_serrano, "Plaza Serrano (Plaza Julio Cortázar)", "Palermo", "Honduras and Jorge Luis Borges", [market_shopping, food_culture], outdoor, 30, 60, none, 4.4).
venue(distrito_arcos, "Distrito Arcos", "Palermo", "Paraguay 4979", [market_shopping, food_culture], mixed, 45, 90, none, 4.3).
venue(monumento_espanoles, "Monumento a la Carta Magna y las Cuatro Regiones Argentinas", "Palermo", "Av. del Libertador and Av. Sarmiento", [history_architecture], outdoor, 10, 20, none, 4.6).
venue(c3, "Centro Cultural de la Ciencia (C3)", "Palermo", "Godoy Cruz 2270", [science, museum_art], indoor, 60, 90, depends, 4.6).
venue(lola_membrives, "Teatro Lola Membrives", "San Nicolás", "Av. Corrientes 1280", [performing_arts], indoor, 90, 150, required, 4.7).
venue(zanjon_granados, "El Zanjón de Granados", "San Telmo", "Defensa 755", [history_architecture], indoor, 60, 75, required, 4.8).
venue(tres_de_febrero, "Parque Tres de Febrero (Bosques de Palermo)", "Palermo", "Av. Infanta Isabel 110", [park_nature], outdoor, 60, 120, none, 4.7).
venue(planetario, "Planetario Galileo Galilei", "Palermo", "Av. Sarmiento and Av. Belisario Roldán", [science, museum_art], indoor, 45, 75, required, 4.6).
venue(parque_thays, "Parque Thays", "Recoleta", "Av. Callao and Brig. Gral. Juan Facundo Quiroga", [park_nature], outdoor, 20, 45, none, 4.4).
venue(puente_mujer, "Puente de la Mujer", "Puerto Madero", "Dique 3, between the two docks", [history_architecture], outdoor, 15, 30, none, 4.7).
venue(plaza_de_mayo, "Plaza de Mayo", "Monserrat", "Av. de Mayo and Bolívar", [history_architecture], outdoor, 20, 40, none, 4.6).
venue(abasto, "Abasto de Buenos Aires", "Balvanera", "Av. Corrientes 3247", [market_shopping, food_culture], indoor, 60, 120, none, 4.3).
venue(fragata_sarmiento, "Buque Museo Fragata ARA Presidente Sarmiento", "Puerto Madero", "Av. Alicia Moreau de Justo and Macacha Güemes, Dique 3", [history_architecture], mixed, 30, 60, required, 4.6).
venue(casa_rosada, "Casa Rosada", "Monserrat", "Balcarce 50. Museum access: Paseo Colón 100.", [history_architecture], indoor, 45, 75, depends, 4.6).
venue(jardin_japones, "Jardín Japonés", "Palermo", "Av. Casares 3450 and Av. Figueroa Alcorta", [park_nature, history_architecture], outdoor, 45, 75, depends, 4.6).
venue(casino_buenos_aires, "Casino Buenos Aires", "Puerto Madero", "Elvira Rawson de Dellepiane 1, Dársena Sur", [nightlife], indoor, 60, 120, none, 4.2).
venue(plaza_dorrego, "Plaza Dorrego", "San Telmo", "Defensa and Humberto I", [history_architecture, market_shopping], outdoor, 20, 45, none, 4.4).
venue(parque_lezama, "Parque Lezama", "San Telmo", "Av. Brasil and Defensa", [park_nature, history_architecture], outdoor, 30, 60, none, 4.5).
venue(museo_agua, "Museo del Agua y de la Historia Sanitaria", "Balvanera", "Riobamba 750, 1st floor", [history_architecture, science], indoor, 45, 75, depends, 4.6).
venue(macn, "Museo Argentino de Ciencias Naturales Bernardino Rivadavia", "Caballito", "Av. Ángel Gallardo 470", [science, museum_art], indoor, 75, 120, depends, 4.5).
venue(usina_arte, "Usina del Arte", "La Boca", "Agustín R. Caffarena 1", [museum_art, performing_arts, history_architecture], indoor, 60, 120, depends, 4.6).
venue(gran_rex, "Teatro Gran Rex", "San Nicolás", "Av. Corrientes 857", [performing_arts], indoor, 90, 150, required, 4.6).
venue(reserva_costanera_sur, "Reserva Ecológica Costanera Sur", "Puerto Madero", "Av. Tristán Achával Rodríguez and Brasil", [park_nature], outdoor, 90, 180, none, 4.5).
venue(teatro_san_martin, "Teatro General San Martín", "San Nicolás", "Av. Corrientes 1530", [performing_arts], indoor, 90, 150, required, 4.7).
venue(parque_centenario, "Parque Centenario", "Caballito", "Av. Díaz Vélez and Leopoldo Marechal", [park_nature, market_shopping], outdoor, 40, 75, none, 4.6).
venue(paseo_la_plaza, "Paseo La Plaza", "San Nicolás", "Av. Corrientes 1660", [performing_arts, food_culture], mixed, 90, 150, required, 4.6).
venue(mercado_san_telmo, "Mercado de San Telmo", "San Telmo", "Defensa and Carlos Calvo", [market_shopping, food_culture], indoor, 45, 90, none, 4.5).
venue(torre_monumental, "Torre Monumental", "Retiro", "Plaza Fuerza Aérea Argentina, Av. del Libertador 49", [history_architecture], indoor, 25, 45, depends, 4.5).
venue(cementerio_recoleta, "Cementerio de la Recoleta", "Recoleta", "Junín 1760", [history_architecture], outdoor, 45, 75, required, 4.3).
venue(biblioteca_nacional, "Biblioteca Nacional Mariano Moreno", "Recoleta", "Agüero 2502", [history_architecture, museum_art], indoor, 45, 90, depends, 4.4).
venue(ateneo, "El Ateneo Grand Splendid", "Recoleta", "Av. Santa Fe 1860", [history_architecture, market_shopping], indoor, 30, 60, none, 4.8).
venue(floralis, "Floralis Genérica", "Recoleta", "Plaza de las Naciones Unidas, Av. Figueroa Alcorta 2301", [history_architecture, park_nature], outdoor, 15, 30, none, 4.7).
venue(malba, "Museo de Arte Latinoamericano de Buenos Aires (MALBA)", "Palermo", "Av. Figueroa Alcorta 3415", [museum_art], indoor, 75, 120, depends, 4.6).
venue(bellas_artes, "Museo Nacional de Bellas Artes", "Recoleta", "Av. del Libertador 1473", [museum_art], indoor, 75, 120, none, 4.8).
venue(teatro_colon, "Teatro Colón", "San Nicolás", "Cerrito 628. Tour box office: Tucumán 1171.", [history_architecture, performing_arts], indoor, 50, 50, required, 4.8).
venue(palacio_barolo, "Palacio Barolo", "Monserrat", "Av. de Mayo 1370", [history_architecture], indoor, 75, 90, required, 4.6).
venue(caminito, "Caminito", "La Boca", "Caminito and Av. Pedro de Mendoza", [history_architecture, museum_art], outdoor, 30, 45, none, 4.5).
venue(feria_mataderos, "Feria de Mataderos", "Mataderos", "Av. de los Corrales and Lisandro de la Torre", [market_shopping, food_culture, performing_arts], outdoor, 90, 150, none, 4.5).
venue(barrio_chino, "Barrio Chino", "Belgrano", "Juramento and Arribeños", [food_culture, market_shopping], mixed, 60, 90, none, unknown).
venue(jardin_botanico, "Jardín Botánico Carlos Thays", "Palermo", "Av. Santa Fe 3951", [park_nature], outdoor, 45, 75, none, 4.6).
venue(fundacion_proa, "Fundación Proa", "La Boca", "Av. Pedro de Mendoza 1929", [museum_art], indoor, 60, 90, none, 4.6).
venue(parque_memoria, "Parque de la Memoria", "Belgrano waterfront", "Av. Costanera Rafael Obligado 6745", [history_architecture, park_nature, museum_art], outdoor, 45, 75, none, 4.6).
venue(palacio_libertad, "Palacio Libertad", "San Nicolás", "Sarmiento 151", [museum_art, history_architecture, performing_arts], indoor, 60, 120, depends, 4.6).
venue(boquense, "Museo de la Pasión Boquense", "La Boca", "Brandsen 805", [sports, history_architecture, museum_art], mixed, 60, 90, required, 4.6).
venue(cafe_tortoni, "Café Tortoni", "Monserrat", "Av. de Mayo 825", [food_culture, history_architecture], indoor, 45, 75, depends, 4.5).
venue(obelisco, "Obelisco", "San Nicolás", "Plaza de la República, Av. Corrientes and 9 de Julio", [history_architecture], outdoor, 10, 20, none, 4.6).

regular_hours(esma_museum, [wednesday, thursday, friday, saturday], any, 600, 1019, 1020).
regular_hours(museo_malvinas, [wednesday, thursday, friday], any, 540, 1019, 1020).
regular_hours(museo_malvinas, [saturday, sunday], any, 660, 1079, 1080).
regular_hours(parque_saavedra, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(lago_regatas, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(esma_campus, [monday, tuesday, wednesday, thursday, friday], any, 540, 1199, 1200).
regular_hours(esma_campus, [saturday, sunday], any, 540, 1259, 1260).
regular_hours(tierra_santa, [friday, saturday, sunday], warm, 960, 1320, 1440).
regular_hours(plaza_irlanda, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 360, 1379, 1380).
regular_hours(museo_moderno, [monday, wednesday, thursday, friday], any, 660, 1139, 1140).
regular_hours(museo_moderno, [saturday, sunday, holiday], any, 660, 1199, 1200).
regular_hours(centro_cultural_san_martin, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1319, 1320).
regular_hours(alto_palermo, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1379, 1380).
regular_hours(arte_decorativo, [wednesday, thursday, friday, saturday, sunday], any, 780, 1110, 1140).
regular_hours(parque_las_heras, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(plaza_serrano, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(distrito_arcos, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 600, 1259, 1260).
regular_hours(monumento_espanoles, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1079, 1080).
regular_hours(c3, [friday, saturday], any, 720, 1079, 1080).
regular_hours(tres_de_febrero, [tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1199, 1200).
regular_hours(parque_thays, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(puente_mujer, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(plaza_de_mayo, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(abasto, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 600, 1319, 1320).
regular_hours(fragata_sarmiento, [thursday, friday], any, 780, 1139, 1140).
regular_hours(fragata_sarmiento, [saturday, sunday, holiday], any, 720, 1139, 1140).
regular_hours(casa_rosada, [wednesday, thursday, friday, saturday, sunday], any, 660, 1079, 1080).
regular_hours(jardin_japones, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 600, 1110, 1125).
regular_hours(casino_buenos_aires, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(plaza_dorrego, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(parque_lezama, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(museo_agua, [monday, tuesday, wednesday, thursday, friday], any, 600, 930, 960).
regular_hours(macn, [tuesday, wednesday, thursday, friday, saturday, sunday], any, 840, 1095, 1140).
regular_hours(reserva_costanera_sur, [tuesday, wednesday, thursday, friday, saturday, sunday, holiday], reserve_summer, 480, 1139, 1140).
regular_hours(reserva_costanera_sur, [tuesday, wednesday, thursday, friday, saturday, sunday, holiday], reserve_winter, 480, 1079, 1080).
regular_hours(parque_centenario, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1199, 1200).
regular_hours(mercado_san_telmo, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 540, 1199, 1200).
regular_hours(torre_monumental, [monday, tuesday, wednesday, thursday, friday], any, 600, 1019, 1020).
regular_hours(torre_monumental, [saturday, sunday, holiday], any, 540, 1019, 1020).
regular_hours(cementerio_recoleta, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 540, 1019, 1020).
regular_hours(biblioteca_nacional, [tuesday, wednesday, thursday, friday, saturday, sunday], any, 840, 1139, 1140).
regular_hours(ateneo, [monday, tuesday, wednesday, thursday], any, 540, 1259, 1260).
regular_hours(ateneo, [friday, saturday], any, 540, 1319, 1320).
regular_hours(ateneo, [sunday], any, 720, 1259, 1260).
regular_hours(malba, [monday, thursday, friday, saturday, sunday], any, 720, 1185, 1200).
regular_hours(malba, [wednesday], any, 660, 1185, 1200).
regular_hours(bellas_artes, [tuesday, wednesday, thursday, friday], any, 660, 1170, 1170).
regular_hours(bellas_artes, [saturday, sunday], any, 600, 1170, 1170).
regular_hours(teatro_colon, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 600, 1005, 1055).
regular_hours(caminito, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 480, 1079, 1080).
regular_hours(feria_mataderos, [sunday], fair_season, 660, 1139, 1140).
regular_hours(barrio_chino, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).
regular_hours(jardin_botanico, [tuesday, wednesday, thursday, friday], warm, 480, 1110, 1140).
regular_hours(jardin_botanico, [saturday, sunday, holiday], warm, 570, 1110, 1140).
regular_hours(jardin_botanico, [tuesday, wednesday, thursday, friday], cool, 480, 1050, 1080).
regular_hours(jardin_botanico, [saturday, sunday, holiday], cool, 570, 1050, 1080).
regular_hours(fundacion_proa, [wednesday, thursday, friday, saturday, sunday], any, 720, 1139, 1140).
regular_hours(parque_memoria, [monday, tuesday, wednesday, thursday, friday, saturday, sunday, holiday], any, 600, 1079, 1080).
regular_hours(palacio_libertad, [wednesday, thursday, friday, saturday, sunday], any, 840, 1199, 1200).
regular_hours(boquense, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 600, 1050, 1080).
regular_hours(obelisco, [monday, tuesday, wednesday, thursday, friday, saturday, sunday], any, 0, 1439, 1440).

hours_policy(esma_museum, published).
hours_policy(museo_malvinas, published).
hours_policy(parque_saavedra, published).
hours_policy(lago_regatas, published).
hours_policy(costanera_norte, unverified).
hours_policy(costa_salguero, calendar).
hours_policy(esma_campus, published).
hours_policy(tierra_santa, seasonal_calendar).
hours_policy(estadio_monumental, calendar).
hours_policy(plaza_irlanda, published).
hours_policy(parque_rivadavia, unverified).
hours_policy(parque_patricios, unverified).
hours_policy(museo_moderno, published).
hours_policy(centro_cultural_san_martin, published).
hours_policy(konex, calendar).
hours_policy(alto_palermo, published).
hours_policy(arte_decorativo, published).
hours_policy(parque_las_heras, published).
hours_policy(plaza_serrano, published).
hours_policy(distrito_arcos, published).
hours_policy(monumento_espanoles, published).
hours_policy(c3, published).
hours_policy(lola_membrives, calendar).
hours_policy(zanjon_granados, calendar).
hours_policy(tres_de_febrero, published).
hours_policy(planetario, calendar).
hours_policy(parque_thays, published).
hours_policy(puente_mujer, published).
hours_policy(plaza_de_mayo, published).
hours_policy(abasto, published).
hours_policy(fragata_sarmiento, published).
hours_policy(casa_rosada, published).
hours_policy(jardin_japones, published).
hours_policy(casino_buenos_aires, published).
hours_policy(plaza_dorrego, published).
hours_policy(parque_lezama, published).
hours_policy(museo_agua, published).
hours_policy(macn, published).
hours_policy(usina_arte, calendar).
hours_policy(gran_rex, calendar).
hours_policy(reserva_costanera_sur, published).
hours_policy(teatro_san_martin, calendar).
hours_policy(parque_centenario, published).
hours_policy(paseo_la_plaza, calendar).
hours_policy(mercado_san_telmo, published).
hours_policy(torre_monumental, published).
hours_policy(cementerio_recoleta, published).
hours_policy(biblioteca_nacional, published).
hours_policy(ateneo, published).
hours_policy(floralis, unverified).
hours_policy(malba, published).
hours_policy(bellas_artes, published).
hours_policy(teatro_colon, published).
hours_policy(palacio_barolo, calendar).
hours_policy(caminito, published).
hours_policy(feria_mataderos, seasonal_calendar).
hours_policy(barrio_chino, published).
hours_policy(jardin_botanico, published).
hours_policy(fundacion_proa, published).
hours_policy(parque_memoria, published).
hours_policy(palacio_libertad, published).
hours_policy(boquense, published).
hours_policy(cafe_tortoni, unverified).
hours_policy(obelisco, published).

holiday_policy(esma_museum, check).
holiday_policy(museo_malvinas, check).
holiday_policy(parque_saavedra, same).
holiday_policy(lago_regatas, same).
holiday_policy(costanera_norte, check).
holiday_policy(costa_salguero, check).
holiday_policy(esma_campus, check).
holiday_policy(tierra_santa, check).
holiday_policy(estadio_monumental, check).
holiday_policy(plaza_irlanda, check).
holiday_policy(parque_rivadavia, check).
holiday_policy(parque_patricios, check).
holiday_policy(museo_moderno, holiday_window).
holiday_policy(centro_cultural_san_martin, check).
holiday_policy(konex, check).
holiday_policy(alto_palermo, check).
holiday_policy(arte_decorativo, check).
holiday_policy(parque_las_heras, same).
holiday_policy(plaza_serrano, same).
holiday_policy(distrito_arcos, check).
holiday_policy(monumento_espanoles, same).
holiday_policy(c3, check).
holiday_policy(lola_membrives, check).
holiday_policy(zanjon_granados, check).
holiday_policy(tres_de_febrero, check).
holiday_policy(planetario, check).
holiday_policy(parque_thays, same).
holiday_policy(puente_mujer, same).
holiday_policy(plaza_de_mayo, same).
holiday_policy(abasto, check).
holiday_policy(fragata_sarmiento, holiday_window).
holiday_policy(casa_rosada, check).
holiday_policy(jardin_japones, same).
holiday_policy(casino_buenos_aires, check).
holiday_policy(plaza_dorrego, same).
holiday_policy(parque_lezama, same).
holiday_policy(museo_agua, closed).
holiday_policy(macn, check).
holiday_policy(usina_arte, check).
holiday_policy(gran_rex, check).
holiday_policy(reserva_costanera_sur, holiday_window).
holiday_policy(teatro_san_martin, check).
holiday_policy(parque_centenario, check).
holiday_policy(paseo_la_plaza, check).
holiday_policy(mercado_san_telmo, check).
holiday_policy(torre_monumental, holiday_window).
holiday_policy(cementerio_recoleta, check).
holiday_policy(biblioteca_nacional, check).
holiday_policy(ateneo, check).
holiday_policy(floralis, check).
holiday_policy(malba, same).
holiday_policy(bellas_artes, check).
holiday_policy(teatro_colon, same).
holiday_policy(palacio_barolo, check).
holiday_policy(caminito, same).
holiday_policy(feria_mataderos, check).
holiday_policy(barrio_chino, same).
holiday_policy(jardin_botanico, holiday_window).
holiday_policy(fundacion_proa, check).
holiday_policy(parque_memoria, holiday_window).
holiday_policy(palacio_libertad, check).
holiday_policy(boquense, check).
holiday_policy(cafe_tortoni, check).
holiday_policy(obelisco, same).

price(esma_museum, ars_centavos(0, 0)).
price(museo_malvinas, ars_centavos(0, 0)).
price(parque_saavedra, ars_centavos(0, 0)).
price(lago_regatas, ars_centavos(0, 0)).
price(costanera_norte, ars_centavos(0, 0)).
price(costa_salguero, varies).
price(esma_campus, ars_centavos(0, 0)).
price(tierra_santa, ars_centavos(3000000, 6000000)).
price(estadio_monumental, varies).
price(plaza_irlanda, ars_centavos(0, 0)).
price(parque_rivadavia, ars_centavos(0, 0)).
price(parque_patricios, ars_centavos(0, 0)).
price(museo_moderno, ars_centavos(500000, 1600000)).
price(centro_cultural_san_martin, varies).
price(konex, varies).
price(alto_palermo, ars_centavos(0, 0)).
price(arte_decorativo, ars_centavos(0, 0)).
price(parque_las_heras, ars_centavos(0, 0)).
price(plaza_serrano, ars_centavos(0, 0)).
price(distrito_arcos, ars_centavos(0, 0)).
price(monumento_espanoles, ars_centavos(0, 0)).
price(c3, ars_centavos(0, 0)).
price(lola_membrives, varies).
price(zanjon_granados, ars_centavos(2600000, 3900000)).
price(tres_de_febrero, ars_centavos(0, 0)).
price(planetario, varies).
price(parque_thays, ars_centavos(0, 0)).
price(puente_mujer, ars_centavos(0, 0)).
price(plaza_de_mayo, ars_centavos(0, 0)).
price(abasto, ars_centavos(0, 0)).
price(fragata_sarmiento, ars_centavos(100000, 100000)).
price(casa_rosada, ars_centavos(0, 0)).
price(jardin_japones, ars_centavos(800000, 2400000)).
price(casino_buenos_aires, ars_centavos(0, 0)).
price(plaza_dorrego, ars_centavos(0, 0)).
price(parque_lezama, ars_centavos(0, 0)).
price(museo_agua, ars_centavos(340000, 630000)).
price(macn, ars_centavos(800000, 2000000)).
price(usina_arte, varies).
price(gran_rex, varies).
price(reserva_costanera_sur, ars_centavos(0, 0)).
price(teatro_san_martin, varies).
price(parque_centenario, ars_centavos(0, 0)).
price(paseo_la_plaza, varies).
price(mercado_san_telmo, ars_centavos(0, 0)).
price(torre_monumental, ars_centavos(200000, 1000000)).
price(cementerio_recoleta, ars_centavos(0, 2757356)).
price(biblioteca_nacional, ars_centavos(0, 0)).
price(ateneo, ars_centavos(0, 0)).
price(floralis, ars_centavos(0, 0)).
price(malba, ars_centavos(1400000, 1400000)).
price(bellas_artes, ars_centavos(0, 0)).
price(teatro_colon, ars_centavos(1800000, 3700000)).
price(palacio_barolo, ars_centavos(960000, 1680000)).
price(caminito, ars_centavos(0, 0)).
price(feria_mataderos, ars_centavos(0, 0)).
price(barrio_chino, ars_centavos(0, 0)).
price(jardin_botanico, ars_centavos(0, 0)).
price(fundacion_proa, varies).
price(parque_memoria, ars_centavos(0, 0)).
price(palacio_libertad, varies).
price(boquense, ars_centavos(1400000, 1900000)).
price(cafe_tortoni, varies).
price(obelisco, ars_centavos(0, 0)).

price_override(museo_moderno, weekday(wednesday), 0, 0).
price_override(museo_moderno, last_weekday(sunday), 0, 0).
price_override(museo_agua, weekday(wednesday), 0, 0).
price_override(torre_monumental, weekday(wednesday), 0, 1000000).
price_override(malba, weekday(wednesday), 700000, 700000).

closed_on(museo_moderno, annual(1,1)).
closed_on(museo_moderno, annual(5,1)).
closed_on(museo_moderno, annual(12,24)).
closed_on(museo_moderno, annual(12,25)).
closed_on(museo_moderno, annual(12,31)).
closed_on(museo_moderno, good_friday).
closed_on(reserva_costanera_sur, annual(1,1)).
closed_on(reserva_costanera_sur, annual(5,1)).
closed_on(reserva_costanera_sur, annual(12,24)).
closed_on(reserva_costanera_sur, annual(12,25)).
closed_on(reserva_costanera_sur, annual(12,31)).
closed_on(torre_monumental, annual(1,1)).
closed_on(torre_monumental, annual(5,1)).
closed_on(torre_monumental, annual(12,24)).
closed_on(torre_monumental, annual(12,25)).
closed_on(torre_monumental, annual(12,31)).
closed_on(torre_monumental, good_friday).
closed_on(malba, annual(1,1)).
closed_on(malba, annual(12,25)).
closed_on(bellas_artes, date(2026,12,24)).
closed_on(bellas_artes, date(2026,12,25)).
closed_on(bellas_artes, date(2026,12,31)).
closed_on(bellas_artes, date(2027,1,1)).
closed_on(teatro_colon, annual(1,1)).
closed_on(teatro_colon, annual(5,1)).
closed_on(teatro_colon, annual(12,24)).
closed_on(teatro_colon, annual(12,25)).
closed_on(teatro_colon, annual(12,31)).
closed_on(jardin_botanico, annual(1,1)).
closed_on(jardin_botanico, annual(5,1)).
closed_on(jardin_botanico, annual(9,21)).
closed_on(jardin_botanico, annual(12,25)).
closed_on(jardin_botanico, good_friday).

special_close(malba, annual(12, 24), 1065, 1080).
special_close(malba, annual(12, 31), 1065, 1080).

entry_grid(teatro_colon, 600, 15).

interest_hours(plaza_dorrego, market_shopping, [sunday], 600, 1020).

interest_schedule(centro_cultural_san_martin, performing_arts).
interest_schedule(centro_cultural_san_martin, museum_art).
interest_schedule(palacio_libertad, performing_arts).
interest_schedule(tierra_santa, performing_arts).
interest_schedule(teatro_colon, performing_arts).
interest_schedule(plaza_serrano, market_shopping).
interest_schedule(plaza_serrano, food_culture).
interest_schedule(parque_centenario, market_shopping).
interest_schedule(parque_rivadavia, market_shopping).
interest_schedule(barrio_chino, market_shopping).
interest_schedule(barrio_chino, food_culture).
interest_schedule(costanera_norte, food_culture).

visit_check(esma_museum, minimum_age).
visit_check(tierra_santa, operator_dates).
visit_check(estadio_monumental, match_day).
visit_check(estadio_monumental, booking).
visit_check(fragata_sarmiento, weather).
visit_check(fragata_sarmiento, conflicting_hours).
visit_check(plaza_dorrego, separate_fair_schedule).
visit_check(reserva_costanera_sur, weather).
visit_check(torre_monumental, weather).
visit_check(cementerio_recoleta, reference_fee).
visit_check(teatro_colon, booking).
visit_check(teatro_colon, seasonal_hours).
visit_check(palacio_barolo, reference_fee).
visit_check(palacio_barolo, booking).
visit_check(feria_mataderos, weather).
visit_check(feria_mataderos, event_date).
visit_check(jardin_botanico, weather).
visit_check(jardin_botanico, municipal_closure).
visit_check(fundacion_proa, exhibition_fee).
visit_check(parque_memoria, conflicting_weekend_hours).
visit_check(palacio_libertad, exhibition_fee).
visit_check(boquense, match_day).
visit_check(boquense, booking).

routing_point(esma_museum, 99804.32, 110279.04, "Museo Sitio de Memoria, interior del predio ESMA").
routing_point(museo_malvinas, 100089.97, 110280.28, "Museo Malvinas, interior del predio ESMA").
routing_point(parque_saavedra, 98738.6670101843, 108765.789176461, "GARCIA DEL RIO AV. y PINTO, CABA").
routing_point(lago_regatas, 102956.16058226, 107555.13866108, "DE LOS OMBUES AV. y TORNQUIST, ERNESTO AV., CABA").
routing_point(costanera_norte, 102960.409883, 109000.195062, "OBLIGADO RAFAEL, AV.COSTANERA 6551, CABA").
routing_point(costa_salguero, 105796.676139203, 106645.464422627, "OBLIGADO RAFAEL, AV.COSTANERA y SALGUERO, JERONIMO, CABA").
routing_point(esma_campus, 99928.317402, 109871.264384, "DEL LIBERTADOR AV. 8151, CABA").
routing_point(tierra_santa, 103482.397436, 108511.545954, "OBLIGADO RAFAEL, AV.COSTANERA 5790, CABA").
routing_point(estadio_monumental, 101271.727442, 109160.909547, "FIGUEROA ALCORTA, PRES. AV. 7597, CABA").
routing_point(plaza_irlanda, 100353.187824137, 101706.717393402, "GAONA AV. y ALVAREZ, DONATO, TTE. GRAL. AV., CABA").
routing_point(parque_rivadavia, 102585.033151209, 101282.873680608, "RIVADAVIA AV. y BEAUCHEF, CABA").
routing_point(parque_patricios, 105289.659102625, 99127.4618910729, "CASEROS AV. y MONTEAGUDO, CABA").
routing_point(museo_moderno, 108489.872099, 100814.483754, "SAN JUAN AV. 350, CABA").
routing_point(centro_cultural_san_martin, 106853.401802, 102648.654304, "SARMIENTO 1551, CABA").
routing_point(konex, 104846.405632, 102510.886631, "SARMIENTO 3131, CABA").
routing_point(alto_palermo, 104828.90479, 104515.269755, "SANTA FE AV. 3253, CABA").
routing_point(arte_decorativo, 105729.173198, 105192.993829, "DEL LIBERTADOR AV. 1902, CABA").
routing_point(parque_las_heras, 105241.055532562, 105080.521115135, "LAS HERAS GENERAL AV. y DIAZ, CNEL. AV., CABA").
routing_point(plaza_serrano, 103025.152315967, 104508.044418856, "HONDURAS y BORGES, JORGE LUIS, CABA").
routing_point(distrito_arcos, 103165.650456, 105339.70457, "PARAGUAY 4979, CABA").
routing_point(monumento_espanoles, 104394.780931439, 106021.557140059, "DEL LIBERTADOR AV. y SARMIENTO AV., CABA").
routing_point(c3, 103142.81456, 105134.253903, "GODOY CRUZ 2270, CABA").
routing_point(lola_membrives, 107200.785183, 102803.441565, "CORRIENTES AV. 1280, CABA").
routing_point(zanjon_granados, 108398.383104, 101384.448918, "DEFENSA 755, CABA").
routing_point(tres_de_febrero, 103819.841505, 106397.482078, "ISABEL, INFANTA AV. 110, CABA").
routing_point(planetario, 104749.128358244, 106451.266145572, "SARMIENTO AV. y ROLDAN, BELISARIO AV., CABA").
routing_point(parque_thays, 107178.085349671, 104809.048249279, "CALLAO AV. y QUIROGA JUAN FACUNDO BRIG. GRAL., CABA").
routing_point(puente_mujer, 108878.845538, 102303.615002, "MOREAU DE JUSTO, ALICIA AV. 900, CABA").
routing_point(plaza_de_mayo, 108235.75827712, 102299.141422165, "DE MAYO AV. y BOLIVAR, CABA").
routing_point(abasto, 104827.560964, 102806.987838, "CORRIENTES AV. 3247, CABA").
routing_point(fragata_sarmiento, 108836.081921046, 102667.111862718, "MOREAU DE JUSTO, ALICIA AV. y GUEMES, MACACHA, CABA").
routing_point(casa_rosada, 108604.302368, 102229.363263, "PASEO COLON AV. 100, CABA").
routing_point(jardin_japones, 104938.896606, 105873.754568, "CASARES AV. 3450, CABA").
routing_point(casino_buenos_aires, 109185.173803, 100533.686351, "RAWSON DE DELLEPIANE, ELVIRA AV. 1, CABA").
routing_point(plaza_dorrego, 108428.393028, 100963.193405, "DEFENSA 1098, CABA").
routing_point(parque_lezama, 108455.158538491, 100429.021345261, "BRASIL AV. y DEFENSA, CABA").
routing_point(museo_agua, 106329.251011, 103214.073321, "RIOBAMBA 750, CABA").
routing_point(macn, 102311.129964, 102679.878683, "GALLARDO, ANGEL AV. 470, CABA").
routing_point(usina_arte, 109830.435644, 100058.801724, "CAFFARENA, AGUSTIN R. 1, CABA").
routing_point(gran_rex, 107743.653896, 102860.551113, "CORRIENTES AV. 857, CABA").
routing_point(reserva_costanera_sur, 109800.404748, 101291.573934, "ACHAVAL RODRIGUEZ, T., DR. AV. 1550, CABA").
routing_point(teatro_san_martin, 106848.285694, 102773.985127, "CORRIENTES AV. 1530, CABA").
routing_point(parque_centenario, 102484.134618331, 102288.137054237, "DIAZ VELEZ AV. y MARECHAL, LEOPOLDO, CABA").
routing_point(paseo_la_plaza, 106733.719122, 102763.186287, "CORRIENTES AV. 1660, CABA").
routing_point(mercado_san_telmo, 108416.953173264, 101079.310961588, "DEFENSA y CALVO, CARLOS AV., CABA").
routing_point(torre_monumental, 108146.917201, 104137.527721, "RAMOS MEJIA, JOSE MARIA, DR. AV. 1315, CABA").
routing_point(cementerio_recoleta, 106506.243426, 104560.622973, "JUNIN 1760, CABA").
routing_point(biblioteca_nacional, 106013.858371, 104935.448292, "AGUERO 2502, CABA").
routing_point(ateneo, 106337.253763, 103699.258015, "SANTA FE AV. 1860, CABA").
routing_point(floralis, 106432.832353, 105140.207519, "FIGUEROA ALCORTA, PRES. AV. 2301, CABA").
routing_point(malba, 105462.457534, 105769.631948, "FIGUEROA ALCORTA, PRES. AV. 3415, CABA").
routing_point(bellas_artes, 106289.997998, 105056.135823, "DEL LIBERTADOR AV. 1473, CABA").
routing_point(teatro_colon, 107325.765629, 103084.856146, "TUCUMAN 1171, CABA").
routing_point(palacio_barolo, 107106.00284, 102197.818298, "DE MAYO AV. 1370, CABA").
routing_point(caminito, 109303.960085292, 98873.1713062735, "DON PEDRO DE MENDOZA AV. y MAGALLANES, CABA").
routing_point(feria_mataderos, 96620.8538993381, 96306.373136024, "DE LOS CORRALES AV. y DE LA TORRE, LISANDRO AV., CABA").
routing_point(barrio_chino, 101216.177179952, 107896.206494475, "JURAMENTO AV. y ARRIBEÑOS, CABA").
routing_point(jardin_botanico, 104166.967069, 105050.559744, "SANTA FE AV. 3951, CABA").
routing_point(fundacion_proa, 109312.796616, 98844.8434734, "DON PEDRO DE MENDOZA AV. 1929, CABA").
routing_point(parque_memoria, 102969.643383, 109169.719241, "OBLIGADO RAFAEL, AV.COSTANERA 6745, CABA").
routing_point(palacio_libertad, 108615.493255, 102772.878245, "SARMIENTO 151, CABA").
routing_point(boquense, 109070.353653, 99196.8631467, "BRANDSEN 805, CABA").
routing_point(cafe_tortoni, 107812.175485, 102264.834758, "DE MAYO AV. 825, CABA").
routing_point(obelisco, 107552.69037931, 102796.297888782, "CORRIENTES AV. y 9 DE JULIO AV., CABA").

evidence(esma_museum, "Wed–Sat 10:00–17:00", "Confirm special dates", "Former officers’ quarters. Saturday tours at 11:00 and 14:00, limited capacity. City lists an age restriction. Campus hours are separate.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/museo-sitio-de-memoria-esma", "https://www.espaciomemoria.ar/visitanos/"]).
evidence(museo_malvinas, "Wed–Fri 09:00–17:00. Sat–Sun 11:00–18:00.", "Confirm special dates", "Independent museum inside the former ESMA campus. Group visits can require coordination.", ["https://museomalvinas.cultura.gob.ar/info/visita/"]).
evidence(parque_saavedra, "Daily 24 hours according to Maps.", "Public grounds", "Use the intersection as the routing pin. Local market hours apply to vendors only.", ["https://buenosaires.gob.ar/espacio-publico/paisaje-urbano/ubicaciones-y-horarios"]).
evidence(lago_regatas, "Lakeside park listed as daily 24 hours on Maps.", "Public grounds", "Walking loop around the lake. Boat rentals have their own schedule and price.", ["https://lagosdepalermo.com/", "https://buenosaires.gob.ar/relaciones-federales-y-vinculacion-interjurisdiccional/conociendo-ba-autoguiado/parque-3-de-febrero"]).
evidence(costanera_norte, "Public promenade. Hours and gates vary by section.", "Public grounds", "The anchor gives the long waterfront a consistent destination. The ecological reserve, cafes and event venues have separate access.", ["https://buenosaires.gob.ar/gcaba_historico/noticias/parque-costero-se-inauguro-un-nuevo-espacio-publico-la-vera-del-rio-de-la", "https://buenosaires.gob.ar/gcaba_historico/noticias/buenos-aires-y-el-rio"]).
evidence(costa_salguero, "See the event organizer’s schedule.", "Event-specific", "Convention center. Public access and admission depend on the specific expo or event.", ["https://ccs.com.ar/agenda.html", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/centro-costa-salguero"]).
evidence(esma_campus, "Mon–Fri 09:00–20:00. Sat–Sun 09:00–21:00.", "Confirm special dates", "Campus grounds and historical walk. Individual institutions and the Museo Sitio have separate hours.", ["https://www.espaciomemoria.ar/visitanos/", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/espacio-memoria-y-derechos-humanos-ex-esma"]).
evidence(tierra_santa, "Summer Fri–Sun 16:00–00:00. Last entry 22:00.", "Operator confirms dates", "Operator lists summer hours. Other seasons and holidays require a schedule check. Showtimes vary.", ["https://tierrasanta.com.ar/ts/informacion/"]).
evidence(estadio_monumental, "Museo River ordinarily daily 10:00–19:00. Stadium access by booked slot.", "Event-specific", "This entry covers a museum and stadium visit. Match days limit hours and can eliminate the full tour. Ticket tiers depend on the tour.", ["https://www.riverplate.com/venta-de-entradas/museo-river-plate", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/museo-river"]).
evidence(plaza_irlanda, "Daily 06:00–23:00 according to Maps.", "Confirm special dates", "Neighborhood park and playground. Fair times are separate.", ["https://buenosaires.gob.ar/noticias/caballito-tres-espacios-verdes-para-disfrutar-al-aire-libre-en-familia", "https://buenosaires.gob.ar/espacio-publico/paisaje-urbano/ubicaciones-y-horarios"]).
evidence(parque_rivadavia, "Park gate hours unverified. Book fair 10:00–18:00 (cool season) or 10:00–20:00 (warm season).", "Check park access", "The published hours are for the booksellers. Verify park access for edge-of-day visits.", ["https://buenosaires.gob.ar/noticias/caballito-tres-espacios-verdes-para-disfrutar-al-aire-libre-en-familia", "https://buenosaires.gob.ar/gcaba_historico/ferias-de-libros"]).
evidence(parque_patricios, "Public park. Park-wide hours unverified.", "Public grounds", "The park and the neighborhood share a name. The routing anchor points to the park.", ["https://buenosaires.gob.ar/gcaba_historico/noticias/las-ferias-portenas-entre-las-opciones-mas-elegidas"]).
evidence(museo_moderno, "Mon and Wed–Fri 11:00–19:00. Sat–Sun 11:00–20:00.", "11:00–20:00 on holidays, including Tue. Check named closures.", "Tue closed on ordinary days. Free on Wed and the last Sun of each month. Standard adult fees in ARS columns.", ["https://museomoderno.org/planea-tu-visita/"]).
evidence(centro_cultural_san_martin, "Building daily 08:00–22:00. Programs by schedule.", "Event-specific", "Separate from Teatro General San Martín. The building, box office and performances follow different schedules.", ["https://elculturalsanmartin.ar/visitanos/", "https://elculturalsanmartin.ar/agenda/"]).
evidence(konex, "See the scheduled show or event.", "Event-specific", "Music and stage programming. The courtyard and indoor halls can have distinct conditions.", ["https://www.cckonex.org/"]).
evidence(alto_palermo, "Mall access daily 08:00–23:00. Individual shops may open later.", "Confirm special dates", "Admission covers mall access. Shopping, food and special activities cost extra.", ["https://www.altopalermo.com.ar/"]).
evidence(arte_decorativo, "Wed–Sun 13:00–19:00. Last entry 18:30.", "Confirm special dates", "Palacio Errázuriz interiors and decorative art. General entry is free without advance reservation.", ["https://museoartedecorativo.cultura.gob.ar/info/visitas/"]).
evidence(parque_las_heras, "Daily 24 hours according to Maps.", "Public grounds", "Routing pin at the avenue corner.", ["https://documentosboletinoficial.buenosaires.gob.ar/publico/PE-DIS-MHFGC-DGCOYP-394-26-ANX.pdf#page=6"]).
evidence(plaza_serrano, "Public square. Artisan market and business hours vary.", "Public grounds", "Use the square as the meeting point. Treat the artisan fair and bar visits as separate schedules.", ["https://turismo.buenosaires.gob.ar/es/atractivo/feria-de-plaza-julio-cort%C3%A1zar"]).
evidence(distrito_arcos, "Shops daily 10:00–21:00. Food Sun–Thu to 22:00, Fri–Sat to 23:00.", "Food to 23:00 on holiday eves. Confirm holiday hours.", "Open-air outlet with indoor stores. Admission is for browsing. Purchases are separate.", ["https://www.distritoarcos.com/?lang=es"]).
evidence(monumento_espanoles, "Street-side viewing. Daylight suggested.", "Public grounds", "Also called Monumento de los Españoles. Brief exterior photo stop.", ["https://buenosaires.gob.ar/gcaba_historico/noticias/monumentos-de-buenos-aires"]).
evidence(c3, "Official visitor service lists Fri–Sat 12:00–18:00.", "Check published program", "Special exhibits can post additional dates. Limited-capacity activities may require a free ticket.", ["https://www.argentina.gob.ar/node/41583", "https://www.argentina.gob.ar/centro-cultural-de-la-ciencia"]).
evidence(lola_membrives, "Curtain times vary by production.", "Event-specific", "Historic Corrientes theater. Use the performance listing for show length, time and price.", ["https://www.plateanet.com/teatro/2235?teatro=LOLA-MEMBRIVES", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/teatro-lola-membrives"]).
evidence(zanjon_granados, "Standard tour slots differ by language, day and month. See booking schedule.", "Special holiday slots posted", "Rates refer to El Zanjón Underground tour. Neighboring-country rate ARS 34,000. Other tours and combos are separate.", ["https://elzanjon.com.ar/en-us/visit/"]).
evidence(tres_de_febrero, "Maps pin Tue–Sun 08:00–20:00. Public park network includes separate areas.", "Public grounds", "This entry covers the park grounds. El Rosedal, Jardín Japonés and Planetario have separate access rules.", ["https://buenosaires.gob.ar/relaciones-federales-y-vinculacion-interjurisdiccional/conociendo-ba-autoguiado/parque-3-de-febrero"]).
evidence(planetario, "Dome shows and guided tours are scheduled by date.", "Event-specific", "Select a specific dome show or visit. Free and paid programming coexist. Exterior park access is separate.", ["https://entradasba.buenosaires.gob.ar/espacios/89", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/planetario-galileo-galilei"]).
evidence(parque_thays, "Daily 24 hours according to Maps.", "Public grounds", "Different place from Jardín Botánico Carlos Thays.", ["https://buenosaires.gob.ar/noticias/ya-se-encuentran-renovados-los-caniles-de-parque-thays"]).
evidence(puente_mujer, "Public pedestrian crossing.", "Public grounds", "Photo stop with restaurants and bars nearby. Restaurant hours and spending are separate.", ["https://turismo.buenosaires.gob.ar/es/node/49882"]).
evidence(plaza_de_mayo, "Public square.", "Public grounds", "Use this row for the plaza and the Casa Rosada facade. Public events can affect access.", ["https://turismo.buenosaires.gob.ar/es/article/sitios-hist%C3%B3ricos"]).
evidence(abasto, "Shops daily 10:00–22:00.", "Confirm special dates", "Indoor amusement area, cinema and food court have their own hours and charges.", ["https://www.abasto-shopping.com.ar/"]).
evidence(fragata_sarmiento, "Thu–Fri 13:00–19:00. Sat–Sun and holidays 12:00–19:00.", "12:00–19:00 per Navy. Weather and events may close it.", "Cash only per Navy. Wed is school groups only. The Navy and a separate Defense page publish different schedules. Use the Navy listing and confirm at edge times.", ["https://www.argentina.gob.ar/armada/museos/buque-presidente-sarmiento", "https://www.argentina.gob.ar/defensa/gestion-cultural/museos/buque-museo-fragata-ara-presidente-sarmiento"]).
evidence(casa_rosada, "Adjacent Museo Casa Rosada Wed–Sun 11:00–18:00. Facade visible from Plaza de Mayo.", "Check museum calendar", "The scheduled experience and price are for Museo Casa Rosada. Guided entry to the government building is a different visit and remains unverified.", ["https://www.argentina.gob.ar/secretariageneral/museo-casa-rosada/horarios-e-informacion", "https://www.argentina.gob.ar/secretariageneral/museo-casa-rosada/visita-el-museo-casa-rosada"]).
evidence(jardin_japones, "Daily 10:00–18:45. Box office to 18:30.", "Same regular hours per operator", "Resident rate requires proof. Garden entry and restaurant spending are separate.", ["https://jardinjapones.org.ar/", "https://jardinjapones.org.ar/en/home/"]).
evidence(casino_buenos_aires, "Listed as daily 24 hours. Confirm any exceptional closure.", "Listed as daily", "Adult-only venue. Maps and an independent listing both show 24-hour access. Entry is separate from gaming or dining.", ["https://casinopuertomaderoargentina.com/"]).
evidence(plaza_dorrego, "Public square. Sunday antiques fair 10:00–17:00.", "Public grounds", "Use the Sunday condition only for the fair. Browsing is free.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/plaza-dorrego", "https://buenosaires.gob.ar/cultura/museos/buenos-aires-museo/ferias-permanentes-de-san-pedro-telmo"]).
evidence(parque_lezama, "Daily 24 hours according to Maps.", "Public grounds", "Adjacent Museo Histórico Nacional has separate hours. The park is a distinct stop from Plaza Dorrego.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/calle-defensa"]).
evidence(museo_agua, "Mon–Fri 10:00–16:00. Last entry 15:30.", "Closed on non-business days", "Free Wed. Guided tours have separate sign-up or start times.", ["https://aysa.com.ar/Museo/inicio"]).
evidence(macn, "Tue–Sun 14:00–19:00. Last entry 18:15.", "Confirm special dates", "Mercosur and neighboring-country rate ARS 14,000. Foreign column reflects rest-of-world adult admission. Electronic payments only.", ["https://www.macnconicet.gob.ar/visitas-reapertura/"]).
evidence(usina_arte, "See current program for exhibitions, tours and performances.", "Event-specific", "Guided visits are free. Ticket and registration rules depend on the programmed activity.", ["https://buenosaires.gob.ar/cultura/programacion-usina-del-arte", "https://buenosaires.gob.ar/gcaba_historico/cultura/usina-del-arte/visitas-guiadas-0"]).
evidence(gran_rex, "Curtain times vary by production.", "Event-specific", "Concert or performance length and seat price depend on the event.", ["https://teatro-granrex.com.ar/"]).
evidence(reserva_costanera_sur, "Tue–Sun and most holidays from 08:00. Nov–Mar to 19:00, Apr–Oct to 18:00.", "Normally open. Closed Dec 24, 25 and 31, Jan 1 and May 1.", "Ordinary Mondays closed. Rain or high wind can close trails or all entrances. Use Brasil as routing anchor.", ["https://buenosaires.gob.ar/gcaba_historico/visita-los-espacios-verdes-de-la-secretaria-de-ambiente/reserva-ecologica-costanera-sur", "https://www.reservacostanera.com.ar/es/la-reserva/donde-estamos/"]).
evidence(teatro_san_martin, "See the play, dance or film listing.", "Event-specific", "Separate from Centro Cultural San Martín. Box-office opening times do not establish show availability.", ["https://complejoteatral.gob.ar/centro-de-informes/"]).
evidence(parque_centenario, "Gated park 08:00–22:00 in summer and 08:00–20:00 in winter.", "Confirm exceptional changes", "Hours are for park access. The book market and other programmed events have separate hours.", ["https://buenosaires.gob.ar/gcaba_historico/parque-centenario/servicios"]).
evidence(paseo_la_plaza, "Performances and stand-up by showtime.", "Event-specific", "Price columns refer to a show. Restaurant visits and browsing the complex are separate.", ["https://www.paseolaplaza.com.ar/agenda"]).
evidence(mercado_san_telmo, "Daily 09:00–20:00.", "Confirm special dates", "Free browsing. Vendors have their own hours and meal prices. Distinct from the Sunday street fair.", ["https://turismo.buenosaires.gob.ar/es/bapictour/selfies-culturales"]).
evidence(torre_monumental, "Mon–Fri 10:00–17:00. Sat–Sun 09:00–17:00.", "09:00–17:00 most holidays. Confirm named closures.", "Viewpoint admission. Free Wed for eligible local residents per the city. Rain closes the viewpoint. The exterior is free.", ["https://buenosaires.gob.ar/cultura/patrimonio-de-la-ciudad/torre-monumental"]).
evidence(cementerio_recoleta, "Tourist entrance daily 09:00–17:00.", "Confirm special dates", "Free for self-guided domestic visitors. Foreign amount is a published Oct–Dec 2026 tariff estimate. Check Entradas BA for the final fee.", ["https://buenosaires.gob.ar/gobierno-y-vinculo-ciudadano/gestion-comunal/cementerio-de-la-recoleta", "https://cementeriorecoleta.ar/visita?lang=es"]).
evidence(biblioteca_nacional, "Public exhibition rooms Tue–Sun 14:00–19:00.", "Check library calendar", "Exhibition access is the default. Reading rooms have other hours. Guided tours require prior contact.", ["https://bn.gob.ar/como-llego", "https://turismo.buenosaires.gob.ar/es/otros-establecimientos/biblioteca-nacional-mariano-moreno"]).
evidence(ateneo, "Maps: Mon–Thu 09:00–21:00, Fri–Sat 09:00–22:00, Sun 12:00–21:00.", "Confirm special dates", "Free bookstore access in the former theater. Café, books and the ticketed Grand Splendid Experience are separate.", ["https://www.yenny-elateneo.com/local/grand-splendid/", "https://directorioicc.sela.org/directory/el-ateneo-grand-splendid/"]).
evidence(floralis, "Outdoor viewing. Plaza-wide gate hours unverified.", "Public grounds", "Recommend daylight for viewing. A flower-opening schedule was unverified.", ["https://buenosaires.gob.ar/noticias/la-musica-y-el-entretenimiento-llegan-la-floralis-con-una-nueva-edicion-de-ciudad-joven-ba"]).
evidence(malba, "Mon and Thu–Sun 12:00–20:00. Wed 11:00–20:00. Tue closed.", "Dec 24 and 31 close 18:00. Dec 25 and Jan 1 closed.", "Wed general admission ARS 7,000. Source lists general pricing and separate credential discounts.", ["https://malba.org.ar/visitar/"]).
evidence(bellas_artes, "Tue–Fri from 11:00. Sat–Sun from 10:00. Last entry 19:30.", "Check listed closures. Dec 24, 25 and 31, 2026 and Jan 1, 2027 closed.", "Permanent collection entry is free. Optional contributions are separate. The official page gives last admission at 19:30.", ["https://www.bellasartes.gob.ar/paginas/planea-tu-visita/", "https://www.mpd.gov.ar/pdf/Guia%20turistica%20A4_compressed.pdf#page=13"]).
evidence(teatro_colon, "Guided tour starts daily 10:00–16:45. English at 11:00, 12:00, 13:00 and 15:00.", "Jan 1, May 1, Dec 24, 25 and 31 closed", "Rates and times are for the guided tour. Performances are separate. Seasonal hours and rehearsals can affect tours.", ["https://teatrocolon.org.ar/visitas-guiadas/"]).
evidence(palacio_barolo, "Daytime and evening guided tours by booked slot.", "Operator calendar", "Amounts shown are the operator’s listed daytime rates. Confirm at checkout. No independent access to the lighthouse.", ["https://palaciobarolotours.com.ar/visitas-guiadas-diurnas/", "https://palaciobarolotours.com/informacion-relevante-para-los-visitantes/"]).
evidence(caminito, "Public street. Daylight suggested.", "Public grounds", "Street museum and photo stop. Galleries, shops and vendors keep separate hours.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/calle-museo-caminito", "https://turismo.buenosaires.gob.ar/es/article/atracciones-gratuitas-circuito-tradicional"]).
evidence(feria_mataderos, "Sun 11:00–19:00, usually Mar–Dec. Check season dates.", "Only if listed for that date", "Open-air folk fair. Rain can cancel it. The event calendar governs fair days, even though Maps displays weekday hours.", ["https://buenosaires.gob.ar/gcaba_historico/feriademataderos", "https://convenciones.emprenzona.com.ar/feria/feriademataderos/feria-de-mataderos/2026-12-13"]).
evidence(barrio_chino, "Public streets. Shops, markets and food halls set their own hours.", "Public grounds", "Start at the entrance arch. Browsing is free and food spending varies.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/barrio-chino"]).
evidence(jardin_botanico, "Tue–Fri from 08:00, weekends and holidays from 09:30. Sep 22–Mar 21 to 19:00, otherwise to 18:00.", "Holiday opening 09:30 except named closures", "Last entry 30 min before close. Closed Jan 1, Good Friday, May 1, Sep 21, municipal workers’ day and Dec 25. Weather may close it.", ["https://buenosaires.gob.ar/vicejefatura/ambiente/jardin-botanico"]).
evidence(fundacion_proa, "Wed–Sun 12:00–19:00.", "See exhibition calendar", "The venue lists the Industria exhibition as free and also lists ARS 7,000 general paid admission. Verify the chosen exhibition.", ["https://www.proa.org/esp/information.php"]).
evidence(parque_memoria, "Park 10:00–18:00 minimum published window. The venue banner shows 19:00 on weekends.", "10:00–18:00 conservative. Venue banner shows 19:00.", "Riverside memorial. Park and PAYS gallery have different hours. Confirm late weekend or holiday visits.", ["https://parquedelamemoria.org.ar/visitar/"]).
evidence(palacio_libertad, "Wed–Sun 14:00–20:00. Performances and tours by schedule.", "Check published program", "Exhibitions generally need no reservation and free options are available. Limited-capacity events may require a ticket.", ["https://palaciolibertad.gob.ar/agenda/"]).
evidence(boquense, "Daily 10:00–18:00. Box office closes at 17:30.", "Event-specific", "Prices shown for adult admission with the Express stadium viewpoint. Match or training schedules can alter access.", ["https://museoboquense.com/inicio/", "https://museoboquense.com/informacion-util/"]).
evidence(cafe_tortoni, "Daily 08:00–21:00.", "Confirm special dates", "Budget for an order. Tango and jazz tickets and showtimes are separate.", ["https://www.cafetortoni.com.ar/index.php/cafe-hoy", "https://turismo.buenosaires.gob.ar/es/gastronomico/caf%C3%A9-tortoni"]).
evidence(obelisco, "Exterior viewing from the public plaza.", "Public grounds", "Free exterior photo stop. The mirador is a separate ticketed visit with timed admission.", ["https://turismo.buenosaires.gob.ar/es/otros-establecimientos/obelisco", "https://turismo.buenosaires.gob.ar/es/article/mirador-obelisco"]).
