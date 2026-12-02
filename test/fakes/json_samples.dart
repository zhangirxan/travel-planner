// real answers copied from the APIs (Open-Meteo, my MockAPI)

const almatyJson = r'''
{"id":1526384,"name":"Almaty","latitude":43.25249,"longitude":76.9115,"elevation":783.0,"feature_code":"PPLA","country_code":"KZ","admin1_id":1526395,"timezone":"Asia/Almaty","population":1977011,"postcodes":["050000"],"country_id":1522867,"country":"Kazakhstan","admin1":"Almaty"}
''';

// a small place: no population, no admin1
const smallPlaceJson = r'''
{"id":1526392,"name":"Alma-Atinskiy","latitude":51.532,"longitude":65.79107,"country_code":"KZ","country":"Kazakhstan"}
''';

const searchJson =
    '{"results":[$almatyJson,$smallPlaceJson],"generationtime_ms":0.1}';

// nothing found: no "results" key at all
const emptySearchJson = '{"generationtime_ms":0.06}';

const forecastJson = r'''
{"latitude":43.26,"longitude":76.95,"current":{"time":"2026-12-03T00:15","temperature_2m":1.5,"weather_code":3,"wind_speed_10m":6.2},"daily":{"time":["2026-12-03","2026-12-04","2026-12-05"],"temperature_2m_max":[1.3,-3.5,-6.2],"temperature_2m_min":[-3.7,-6.2,-8.9]}}
''';

const tripJson = r'''
{"createdAt":"2026-12-02T15:54:24.850Z","name":"Cecelia O'Hara","id":"1","cityId":1526384,"cityName":"Almaty","country":"Kazakhstan","countryCode":"KZ","latitude":43.25249,"longitude":76.9115,"startDate":"2026-12-09T00:00:00.000Z","endDate":"2026-12-12T00:00:00.000Z","budget":0,"notes":null,"rating":null,"status":"planned"}
''';
