.pragma library

// Datenaufbereitung für das Wetter-Widget. Quelle: Bright Sky (offene DWD-Daten).

var API = "https://api.brightsky.dev";

var CONDITION_TEXT = {
    "clear-day": "Sonnig",
    "clear-night": "Klar",
    "partly-cloudy-day": "Heiter bis wolkig",
    "partly-cloudy-night": "Teils bewölkt",
    "cloudy": "Bewölkt",
    "fog": "Nebel",
    "wind": "Windig",
    "rain": "Regen",
    "sleet": "Schneeregen",
    "snow": "Schnee",
    "hail": "Hagel",
    "thunderstorm": "Gewitter"
};

// Kurzform für enge Spalten (10-Tage-Liste)
var CONDITION_SHORT = {
    "clear-day": "Sonnig", "clear-night": "Klar", "partly-cloudy-day": "Heiter",
    "partly-cloudy-night": "Teils klar", "cloudy": "Bewölkt", "fog": "Nebel", "wind": "Windig",
    "rain": "Regen", "sleet": "Schneeregen", "snow": "Schnee", "hail": "Hagel", "thunderstorm": "Gewitter"
};

// Leitfarbe je Wetterlage, z. B. für den Farbstreifen in der 10-Tage-Liste.
var CONDITION_ACCENT = {
    "clear-day": "#ffa000",
    "clear-night": "#f2d675",
    "partly-cloudy-day": "#ffc94a",
    "partly-cloudy-night": "#c9b86a",
    "cloudy": "#9aa7b8",
    "fog": "#b3bcc8",
    "wind": "#3fbfc4",
    "rain": "#2f8fff",
    "sleet": "#6fb4ff",
    "snow": "#9fdcff",
    "hail": "#7fb2e5",
    "thunderstorm": "#9b5cff"
};

var SEVERITY = {
    "minor":    { color: "#ffd60a", text: "#2b2300", label: "Wetterwarnung" },
    "moderate": { color: "#ff8f00", text: "#ffffff", label: "Markantes Wetter" },
    "severe":   { color: "#e53935", text: "#ffffff", label: "Unwetterwarnung" },
    "extreme":  { color: "#8e24aa", text: "#ffffff", label: "Extremes Unwetter" }
};
var SEVERITY_RANK = { "minor": 1, "moderate": 2, "severe": 3, "extreme": 4 };

var WEEKDAYS = ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"];
var WEEKDAYS_LONG = ["Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"];

function pad(n) { return n < 10 ? "0" + n : "" + n; }

function isoLocalDate(d) {
    return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
}

function forecastUrl(lat, lon) {
    var start = new Date();
    start.setHours(0, 0, 0, 0);
    var end = new Date(start.getTime() + 10 * 86400000);
    return API + "/weather?lat=" + lat + "&lon=" + lon
        + "&date=" + isoLocalDate(start) + "T00:00"
        + "&last_date=" + isoLocalDate(end) + "T23:00"
        + "&tz=Europe/Berlin";
}

function currentUrl(lat, lon) {
    return API + "/current_weather?lat=" + lat + "&lon=" + lon + "&tz=Europe/Berlin";
}

function alertsUrl(lat, lon) {
    return API + "/alerts?lat=" + lat + "&lon=" + lon + "&tz=Europe/Berlin";
}

// ---------- Formatierung ----------

function fmtTemp(t) {
    if (t === null || t === undefined || isNaN(t)) return "–";
    var r = Math.round(t);
    if (r === 0) r = 0; // verhindert "-0"
    return r + "°";
}

function fmtNum(v, digits) {
    if (v === null || v === undefined || isNaN(v)) return "–";
    return v.toFixed(digits).replace(".", ",");
}

function fmtTime(d) { return pad(d.getHours()) + ":" + pad(d.getMinutes()); }

function windDirText(deg) {
    if (deg === null || deg === undefined) return "";
    var dirs = ["N", "NO", "O", "SO", "S", "SW", "W", "NW"];
    return dirs[Math.round(((deg % 360) / 45)) % 8];
}

function dayLabel(d) {
    var today = new Date();
    today.setHours(0, 0, 0, 0);
    var diff = Math.round((new Date(d.getFullYear(), d.getMonth(), d.getDate()) - today) / 86400000);
    if (diff === 0) return "Heute";
    if (diff === 1) return "Morgen";
    return WEEKDAYS[d.getDay()] + " " + d.getDate() + "." + (d.getMonth() + 1) + ".";
}

function fmtWhen(d) {
    var today = new Date();
    var label = d.toDateString() === today.toDateString() ? "heute" : dayLabel(d);
    if (label === "Morgen") label = "morgen";
    return label + " " + fmtTime(d);
}

// ---------- Farben ----------

var TEMP_STOPS = [
    [-15, "#8a5cff"], [-8, "#4f6bff"], [-2, "#2f9bff"], [2, "#2cc6e8"],
    [7, "#2fd39a"], [12, "#8bd94a"], [17, "#ffd23f"], [22, "#ffa62b"],
    [27, "#ff6b3d"], [33, "#e8384f"]
];

function hexToRgb(h) {
    return [parseInt(h.substr(1, 2), 16), parseInt(h.substr(3, 2), 16), parseInt(h.substr(5, 2), 16)];
}

function toHex(rgb) {
    var s = "#";
    for (var i = 0; i < 3; i++) {
        var v = Math.max(0, Math.min(255, Math.round(rgb[i])));
        s += (v < 16 ? "0" : "") + v.toString(16);
    }
    return s;
}

function tempColor(t) {
    if (t === null || t === undefined || isNaN(t)) return "#9aa7b8";
    if (t <= TEMP_STOPS[0][0]) return TEMP_STOPS[0][1];
    for (var i = 1; i < TEMP_STOPS.length; i++) {
        if (t <= TEMP_STOPS[i][0]) {
            var a = TEMP_STOPS[i - 1], b = TEMP_STOPS[i];
            var f = (t - a[0]) / (b[0] - a[0]);
            var ca = hexToRgb(a[1]), cb = hexToRgb(b[1]);
            return toHex([ca[0] + (cb[0] - ca[0]) * f, ca[1] + (cb[1] - ca[1]) * f, ca[2] + (cb[2] - ca[2]) * f]);
        }
    }
    return TEMP_STOPS[TEMP_STOPS.length - 1][1];
}

// Auf hellem Hintergrund werden helle Töne (gelb, türkis) abgedunkelt, damit Text lesbar bleibt.
function tempTextColor(t, darkTheme) {
    var c = tempColor(t);
    if (darkTheme) return c;
    var rgb = hexToRgb(c);
    return toHex([rgb[0] * 0.72, rgb[1] * 0.72, rgb[2] * 0.72]);
}

// ---------- Physik ----------

// Windchill nach DWD/JAG-TI (T in °C, v in km/h).
function feelsLike(t, windKmh) {
    if (t === null || t === undefined) return null;
    if (t <= 10 && windKmh !== null && windKmh > 4.8) {
        var v = Math.pow(windKmh, 0.16);
        return 13.12 + 0.6215 * t - 11.37 * v + 0.3965 * t * v;
    }
    return t;
}

// Sonnenauf-/-untergang (Algorithmus wie suncalc, Genauigkeit ~1 min).
function sunTimes(date, lat, lon) {
    var rad = Math.PI / 180, dayMs = 86400000, J1970 = 2440588, J2000 = 2451545;
    var noonLocal = new Date(date.getFullYear(), date.getMonth(), date.getDate(), 12, 0, 0);
    var lw = -lon * rad, phi = lat * rad;
    var d = noonLocal.valueOf() / dayMs - 0.5 + J1970 - J2000;
    var n = Math.round(d - 0.0009 - lw / (2 * Math.PI));
    var ds = 0.0009 + lw / (2 * Math.PI) + n;
    var M = rad * (357.5291 + 0.98560028 * ds);
    var C = rad * (1.9148 * Math.sin(M) + 0.02 * Math.sin(2 * M) + 0.0003 * Math.sin(3 * M));
    var L = M + C + rad * 102.9372 + Math.PI;
    var dec = Math.asin(Math.sin(rad * 23.4397) * Math.sin(L));
    var jNoon = J2000 + ds + 0.0053 * Math.sin(M) - 0.0069 * Math.sin(2 * L);
    var cosW = (Math.sin(-0.833 * rad) - Math.sin(phi) * Math.sin(dec)) / (Math.cos(phi) * Math.cos(dec));
    function fromJulian(j) { return new Date((j + 0.5 - J1970) * dayMs); }
    if (cosW > 1 || cosW < -1) return { rise: null, set: null, noon: fromJulian(jNoon) };
    var w = Math.acos(cosW);
    var jSet = J2000 + (w + lw) / (2 * Math.PI) + n + 0.0053 * Math.sin(M) - 0.0069 * Math.sin(2 * L);
    var jRise = jNoon - (jSet - jNoon);
    return { rise: fromJulian(jRise), set: fromJulian(jSet), noon: fromJulian(jNoon) };
}

// ---------- Symbole ----------

function isDaytime(d, sun) {
    if (!sun || !sun.rise || !sun.set) return d.getHours() >= 7 && d.getHours() < 17;
    return d >= sun.rise && d < sun.set;
}

function wetSymbol(condition, temp) {
    if (condition === "thunderstorm") return "thunderstorm";
    if (condition === "hail") return "hail";
    if (condition === "snow") return "snow";
    if (condition === "sleet") return "sleet";
    if (temp !== null && temp <= 0.5) return "snow";
    if (temp !== null && temp <= 2) return "sleet";
    return "rain";
}

// Der DWD-Code meldet tagsüber fast immer "cloudy"; die Sonnenminuten verraten,
// ob es trotzdem freundlich wird. Daraus entsteht das farbige Stundensymbol.
function hourSymbol(h, daytime) {
    var ic = h.icon || "cloudy";
    if (ic === "rain" || ic === "sleet" || ic === "snow" || ic === "hail" || ic === "thunderstorm") return ic;
    if (h.precipitation !== null && h.precipitation >= 0.2) return wetSymbol(h.condition, h.temperature);
    if (ic === "fog" || ic === "wind") return ic;
    if (daytime) {
        if (h.sunshine !== null && h.sunshine !== undefined) {
            if (h.sunshine >= 45) return "clear-day";
            if (h.sunshine >= 15) return "partly-cloudy-day";
        }
        if (h.cloud_cover !== null && h.cloud_cover !== undefined) {
            if (h.cloud_cover < 25) return "clear-day";
            if (h.cloud_cover < 70) return "partly-cloudy-day";
        }
        return ic === "clear-night" ? "clear-day" : (ic === "partly-cloudy-night" ? "partly-cloudy-day" : ic);
    }
    if (h.cloud_cover !== null && h.cloud_cover !== undefined) {
        if (h.cloud_cover < 25) return "clear-night";
        if (h.cloud_cover < 70) return "partly-cloudy-night";
    }
    return ic === "clear-day" ? "clear-night" : (ic === "partly-cloudy-day" ? "partly-cloudy-night" : ic);
}

function daySymbol(day) {
    if (day.thunder) return "thunderstorm";
    if (day.precipDaytime >= 1.0 || (day.maxProb >= 60 && day.precipSum >= 0.5)) {
        return wetSymbol(day.wetCondition, day.wetTemp);
    }
    var ratio = day.daylightMin > 0 ? day.sunshineMin / day.daylightMin : 0;
    if (day.fogHours >= 5 && ratio < 0.2) return "fog";
    if (day.sunshineMin !== null && day.hasSunshine) {
        if (ratio >= 0.55) return "clear-day";
        if (ratio >= 0.2) return "partly-cloudy-day";
    } else if (day.avgCloudDay !== null) {
        if (day.avgCloudDay < 30) return "clear-day";
        if (day.avgCloudDay < 70) return "partly-cloudy-day";
    }
    if (day.gustMax >= 60) return "wind";
    return "cloudy";
}

// ---------- Aufbereitung ----------

function num(v) { return (v === null || v === undefined) ? null : v; }

function processForecast(json, lat, lon) {
    var raw = (json && json.weather) ? json.weather : [];
    var hours = [];
    var sunCache = {};
    for (var i = 0; i < raw.length; i++) {
        var r = raw[i];
        var d = new Date(r.timestamp);
        var key = isoLocalDate(d);
        if (!sunCache[key]) sunCache[key] = sunTimes(d, lat, lon);
        var day = isDaytime(d, sunCache[key]);
        var h = {
            time: d.getTime(),
            hour: d.getHours(),
            dayKey: key,
            temperature: num(r.temperature),
            precipitation: num(r.precipitation),
            probability: num(r.precipitation_probability),
            sunshine: num(r.sunshine),
            windSpeed: num(r.wind_speed),
            windGust: num(r.wind_gust_speed),
            windDir: num(r.wind_direction),
            cloud: num(r.cloud_cover),
            pressure: num(r.pressure_msl),
            humidity: num(r.relative_humidity),
            condition: r.condition,
            daytime: day
        };
        h.symbol = hourSymbol({
            icon: r.icon, condition: r.condition, temperature: h.temperature,
            precipitation: h.precipitation, sunshine: h.sunshine, cloud_cover: h.cloud
        }, day);
        hours.push(h);
    }

    var byDay = {};
    var order = [];
    for (var j = 0; j < hours.length; j++) {
        var hh = hours[j];
        if (!byDay[hh.dayKey]) { byDay[hh.dayKey] = []; order.push(hh.dayKey); }
        byDay[hh.dayKey].push(hh);
    }

    var days = [];
    var todayKey = isoLocalDate(new Date());
    for (var k = 0; k < order.length; k++) {
        var list = byDay[order[k]];
        if (list.length < 18 && order[k] !== todayKey) continue; // angeschnittene Randtage weglassen
        var first = new Date(list[0].time);
        var sun = sunCache[order[k]];
        var dd = {
            key: order[k], date: first.getTime(), label: dayLabel(first),
            weekday: WEEKDAYS_LONG[first.getDay()],
            min: null, max: null, precipSum: 0, precipDaytime: 0, maxProb: 0,
            sunshineMin: 0, hasSunshine: false, gustMax: 0, fogHours: 0, thunder: false,
            wetCondition: null, wetTemp: null, avgCloudDay: null,
            rise: sun.rise ? sun.rise.getTime() : null, set: sun.set ? sun.set.getTime() : null,
            daylightMin: (sun.rise && sun.set) ? (sun.set - sun.rise) / 60000 : 0
        };
        var cloudSum = 0, cloudN = 0, wetMax = -1;
        for (var m = 0; m < list.length; m++) {
            var x = list[m];
            if (x.temperature !== null) {
                if (dd.min === null || x.temperature < dd.min) dd.min = x.temperature;
                if (dd.max === null || x.temperature > dd.max) dd.max = x.temperature;
            }
            if (x.precipitation !== null) {
                dd.precipSum += x.precipitation;
                if (x.daytime || (x.hour >= 7 && x.hour <= 21)) dd.precipDaytime += x.precipitation;
                if (x.precipitation > wetMax) { wetMax = x.precipitation; dd.wetCondition = x.condition; dd.wetTemp = x.temperature; }
            }
            if (x.probability !== null && x.hour >= 6 && x.hour <= 22) dd.maxProb = Math.max(dd.maxProb, x.probability);
            if (x.sunshine !== null) { dd.sunshineMin += x.sunshine; dd.hasSunshine = true; }
            if (x.windGust !== null) dd.gustMax = Math.max(dd.gustMax, x.windGust);
            if (x.symbol === "fog" && x.daytime) dd.fogHours++;
            if (x.symbol === "thunderstorm") dd.thunder = true;
            if (x.daytime && x.cloud !== null) { cloudSum += x.cloud; cloudN++; }
        }
        dd.avgCloudDay = cloudN ? cloudSum / cloudN : null;
        dd.symbol = daySymbol(dd);
        dd.text = CONDITION_SHORT[dd.symbol] || "";
        dd.accent = CONDITION_ACCENT[dd.symbol] || "#9aa7b8";
        days.push(dd);
    }
    return { hours: hours, days: days };
}

function processCurrent(json) {
    if (!json || !json.weather) return null;
    var w = json.weather;
    var station = (json.sources && json.sources.length) ? json.sources[0].station_name : "";
    return {
        time: new Date(w.timestamp).getTime(),
        temperature: num(w.temperature),
        windSpeed: num(w.wind_speed_10 !== undefined ? w.wind_speed_10 : w.wind_speed_30),
        windGust: num(w.wind_gust_speed_10 !== undefined ? w.wind_gust_speed_10 : w.wind_gust_speed_30),
        windDir: num(w.wind_direction_10 !== undefined ? w.wind_direction_10 : w.wind_direction_30),
        humidity: num(w.relative_humidity),
        precip60: num(w.precipitation_60),
        pressure: num(w.pressure_msl),
        cloud: num(w.cloud_cover),
        condition: w.condition,
        icon: w.icon,
        station: station ? station.charAt(0) + station.substr(1).toLowerCase().replace(/-(\w)/g, function (m, c) { return "-" + c.toUpperCase(); }) : ""
    };
}

function processAlerts(json) {
    var out = [];
    var now = Date.now();
    var list = (json && json.alerts) ? json.alerts : [];
    for (var i = 0; i < list.length; i++) {
        var a = list[i];
        var expires = a.expires ? new Date(a.expires).getTime() : null;
        if (expires && expires < now) continue;
        var sev = SEVERITY[a.severity] ? a.severity : "minor";
        out.push({
            event: a.event_de || a.event_en || "Warnung",
            headline: a.headline_de || a.headline_en || "",
            description: (a.description_de || a.description_en || "").trim(),
            instruction: (a.instruction_de || a.instruction_en || "").trim(),
            severity: sev,
            rank: SEVERITY_RANK[sev],
            color: SEVERITY[sev].color,
            textColor: SEVERITY[sev].text,
            label: SEVERITY[sev].label,
            onset: a.onset ? new Date(a.onset).getTime() : null,
            expires: expires
        });
    }
    out.sort(function (p, q) { return q.rank - p.rank || (p.onset || 0) - (q.onset || 0); });
    return out;
}

function placeFromAlerts(json) {
    if (json && json.location && json.location.name_short) return json.location.name_short;
    return "";
}

// Symbol für "Jetzt": Messung schlägt Vorhersage, wenn es tatsächlich nass ist.
function nowSymbol(current, hour) {
    var base = hour ? hour.symbol : "cloudy";
    if (!current) return base;
    var c = current.condition;
    var wet = c === "rain" || c === "snow" || c === "sleet" || c === "hail" || c === "thunderstorm";
    if (wet && (current.precip60 === null || current.precip60 > 0)) return wetSymbol(c, current.temperature);
    if (c === "fog") return "fog";
    return base;
}

function currentHourIndex(hours, nowMs) {
    var best = -1;
    for (var i = 0; i < hours.length; i++) {
        if (hours[i].time <= nowMs) best = i; else break;
    }
    return best;
}

// Luftdruck-Tendenz der letzten 3 Stunden (Vorhersage-Reihe, da sie lückenlos ist).
function pressureTrend(hours, nowMs) {
    var i = currentHourIndex(hours, nowMs);
    if (i < 3 || hours[i].pressure === null || hours[i - 3].pressure === null) return null;
    var diff = hours[i].pressure - hours[i - 3].pressure;
    var word = diff > 1 ? "steigt" : (diff < -1 ? "fällt" : "gleichbleibend");
    var arrow = diff > 1 ? "↗" : (diff < -1 ? "↘" : "→");
    return { value: hours[i].pressure, diff: diff, word: word, arrow: arrow };
}
