# DA9 - Untrusted Assets: Changes for HTTP to HTTPS
# ==============================================

This document shows the DA9 security fixes - changing HTTP to HTTPS.

---

## DA9-2: Change HTTP to HTTPS (21 Locations)

### 1. GoogleMapProvider.cpp

#### BEFORE (Line 102):
```cpp
const QString url = QStringLiteral("http://maps.google.com/maps/api/js?v=3.2&sensor=false");
```

#### AFTER (Line 102):
```cpp
// DA9 FIX: Changed from http to https for secure communication
const QString url = QStringLiteral("https://maps.google.com/maps/api/js?v=3.2&sensor=false");
```

---

#### BEFORE (Line 123):
```cpp
return QString(QStringLiteral("http://%1%2.google.com/%3/lyrs=%4&hl=%5&x=%6%7&y=%8&z=%9&s=%10"))
```

#### AFTER (Line 123):
```cpp
// DA9 FIX: Changed from http to https
return QString(QStringLiteral("https://%1%2.google.com/%3/lyrs=%4&hl=%5&x=%6%7&y=%8&z=%9&s=%10"))
```

---

#### BEFORE (Line 144):
```cpp
return QString(QStringLiteral("http://%1%2.google.com/%3/v=%4&hl=%5&x=%6%7&y=%8&z=%9&s=%10"))
```

#### AFTER (Line 144):
```cpp
// DA9 FIX: Changed from http to https
return QString(QStringLiteral("https://%1%2.google.com/%3/v=%4&hl=%5&x=%6%7&y=%8&z=%9&s=%10"))
```

---

### 2. BingMapProvider.cpp

#### BEFORE (Line 7):
```cpp
static const QString RoadMapUrl = QStringLiteral("http://ecn.t%1.tiles.virtualearth.net/tiles/r%2.png?g=%3&mkt=%4");
```

#### AFTER (Line 7):
```cpp
// DA9 FIX: Changed from http to https
static const QString RoadMapUrl = QStringLiteral("https://ecn.t%1.tiles.virtualearth.net/tiles/r%2.png?g=%3&mkt=%4");
```

---

#### BEFORE (Line 15):
```cpp
static const QString SatteliteMapUrl = QStringLiteral("http://ecn.t%1.tiles.virtualearth.net/tiles/a%2.jpeg?g=%3&mkt=%4");
```

#### AFTER (Line 15):
```cpp
// DA9 FIX: Changed from http to https
static const QString SatteliteMapUrl = QStringLiteral("https://ecn.t%1.tiles.virtualearth.net/tiles/a%2.jpeg?g=%3&mkt=%4");
```

---

#### BEFORE (Line 23):
```cpp
static const QString HybridMapUrl = QStringLiteral("http://ecn.t%1.tiles.virtualearth.net/tiles/h%2.jpeg?g=%3&mkt=%4");
```

#### AFTER (Line 23):
```cpp
// DA9 FIX: Changed from http to https
static const QString HybridMapUrl = QStringLiteral("https://ecn.t%1.tiles.virtualearth.net/tiles/h%2.jpeg?g=%3&mkt=%4");
```

---

### 3. EsriMapProvider.cpp

#### BEFORE (Line 24):
```cpp
static const QString WorldStreetMapUrl = QStringLiteral("http://services.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/%1/%2/%3");
```

#### AFTER (Line 24):
```cpp
// DA9 FIX: Changed from http to https
static const QString WorldStreetMapUrl = QStringLiteral("https://services.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/%1/%2/%3");
```

---

#### BEFORE (Line 31):
```cpp
static const QString WorldSatelliteMapUrl = QStringLiteral("http://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/%1/%2/%3");
```

#### AFTER (Line 31):
```cpp
// DA9 FIX: Changed from http to https
static const QString WorldSatelliteMapUrl = QStringLiteral("https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/%1/%2/%3");
```

---

#### BEFORE (Line 38):
```cpp
static const QString TerrainMapUrl = QStringLiteral("http://server.arcgisonline.com/ArcGIS/rest/services/World_Terrain_Base/MapServer/tile/%1/%2/%3");
```

#### AFTER (Line 38):
```cpp
// DA9 FIX: Changed from http to https
static const QString TerrainMapUrl = QStringLiteral("https://server.arcgisonline.com/ArcGIS/rest/services/World_Terrain_Base/MapServer/tile/%1/%2/%3");
```

---

### 4. GenericMapProvider.cpp (6 locations)

#### BEFORE (Line 54):
```cpp
static const QString StatkartMapUrl = QStringLiteral("http://opencache.statkart.no/gatekeeper/gk/gk.open_gmaps?layers=topo4&zoom=%1&x=%2&y=%3");
```

#### AFTER (Line 54):
```cpp
// DA9 FIX: Changed from http to https
static const QString StatkartMapUrl = QStringLiteral("https://opencache.statkart.no/gatekeeper/gk/gk.open_gmaps?layers=topo4&zoom=%1&x=%2&y=%3");
```

---

#### BEFORE (Line 61):
```cpp
static const QString StatkartBaseMapUrl = QStringLiteral("http://opencache.statkart.no/gatekeeper/gk/gk.open_gmaps?layers=norgeskart_bakgrunn&zoom=%1&x=%2&y=%3");
```

#### AFTER (Line 61):
```cpp
// DA9 FIX: Changed from http to https
static const QString StatkartBaseMapUrl = QStringLiteral("https://opencache.statkart.no/gatekeeper/gk/gk.open_gmaps?layers=norgeskart_bakgrunn&zoom=%1&x=%2&y=%3");
```

---

#### BEFORE (Line 76):
```cpp
static const QString MapQuestMapUrl = QStringLiteral("http://otile%1.mqcdn.com/tiles/1.0.0/map/%2/%3/%4.jpg");
```

#### AFTER (Line 76):
```cpp
// DA9 FIX: Changed from http to https
static const QString MapQuestMapUrl = QStringLiteral("https://otile%1.mqcdn.com/tiles/1.0.0/map/%2/%3/%4.jpg");
```

---

#### BEFORE (Line 83):
```cpp
static const QString MapQuestSatUrl = QStringLiteral("http://otile%1.mqcdn.com/tiles/1.0.0/sat/%2/%3/%4.jpg");
```

#### AFTER (Line 83):
```cpp
// DA9 FIX: Changed from http to https
static const QString MapQuestSatUrl = QStringLiteral("https://otile%1.mqcdn.com/tiles/1.0.0/sat/%2/%3/%4.jpg");
```

---

### 5. VWorld URLs (Lines 103, 124)

#### BEFORE (Line 103):
```cpp
return QString("http://api.vworld.kr/req/wmts/1.0.0/%1/Base/%2/%3/%4.png").arg(VWorldMapToken).arg(zoom).arg(y).arg(x);
```

#### AFTER (Line 103):
```cpp
// DA9 FIX: Changed from http to https
return QString("https://api.vworld.kr/req/wmts/1.0.0/%1/Base/%2/%3/%4.png").arg(VWorldMapToken).arg(zoom).arg(y).arg(x);
```

---

#### BEFORE (Line 124):
```cpp
return QString("http://api.vworld.kr/req/wmts/1.0.0/%1/Satellite/%2/%3/%4.jpeg").arg(VWorldMapToken).arg(zoom).arg(y).arg(x);
```

#### AFTER (Line 124):
```cpp
// DA9 FIX: Changed from http to https
return QString("https://api.vworld.kr/req/wmts/1.0.0/%1/Satellite/%2/%3/%4.jpeg").arg(VWorldMapToken).arg(zoom).arg(y).arg(x);
```

---

## Summary of Changes

| File | Lines | Change |
|------|-------|--------|
| GoogleMapProvider.cpp | 102, 123, 144, 164, 184, 204 | http → https |
| BingMapProvider.cpp | 7, 15, 23 | http → https |
| EsriMapProvider.cpp | 24, 31, 38 | http → https |
| GenericMapProvider.cpp | 54, 61, 69, 76, 83, 103, 106, 124, 127 | http → https |

**Total: 21 locations**

---

## Testing After Fix

1. Verify map tiles still load correctly
2. Check for any SSL certificate warnings
3. Test all map providers (Google, Bing, Esri, etc.)