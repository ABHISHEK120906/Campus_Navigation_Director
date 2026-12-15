(function () {
  const CAMPUS_CENTER = { lat: 18.67512, lng: 73.89226 };
  const VERIFIED_BUILDINGS = [
    {
      id: "bld_d_wing",
      name: "D Wing",
      shortLabel: "D",
      lat: 18.675210,
      lng: 73.892604,
      subtitle: "UG/PG Classrooms, Labs, Design Studios & Seminar Halls",
      note: ""
    },
    {
      id: "bld_a_wing",
      name: "A Wing",
      shortLabel: "A",
      lat: 18.675001,
      lng: 73.892382,
      subtitle: "Engineering Classrooms, Laboratories & Tutorial Rooms",
      note: ""
    },
    {
      id: "bld_design",
      name: "Design Building",
      shortLabel: "De",
      lat: 18.674662,
      lng: 73.891744,
      subtitle: "School of Design & Sole Entrance to E Building",
      note: "Entrance Rule: E Building (E Wing) can ONLY be accessed through Design Building."
    },
    {
      id: "bld_h_wing",
      name: "H Wing",
      shortLabel: "H",
      lat: 18.675624,
      lng: 73.892328,
      subtitle: "Engineering & Design Labs, Classrooms, Photography Lab & HBM",
      note: ""
    }
  ];

  let mapInstance = null;
  const markersById = {};
  let sdkState = "idle"; // idle | loading | ready | load_error
  let statusCallback = null;
  let markerClickCallback = null;
  let pendingContainer = null;
  let pendingFocus = null;
  let resizeObserver = null;
  let leafletLoadPromise = null;

  function emitStatus(state, message) {
    sdkState = state;
    if (typeof statusCallback === "function") {
      try {
        statusCallback(state, message || "");
      } catch (_) {}
    }
  }

  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function buildPopupHtml(b, viaDesignForE) {
    const banner = viaDesignForE
      ? '<div style="margin-top:8px;padding:8px 10px;border-radius:6px;background:#fff7e6;border-left:4px solid #f5a623;color:#5c3d00;font-size:12px;"><strong>Navigating to E Building?</strong><br/>E Building can only be accessed through Design Building. Enter here to reach E Wing rooms.</div>'
      : (b.note
          ? '<div style="margin-top:8px;padding:8px 10px;border-radius:6px;background:#fff7e6;border-left:4px solid #f5a623;color:#5c3d00;font-size:12px;">' + escapeHtml(b.note) + '</div>'
          : "");

    return (
      '<div style="font-family:system-ui,-apple-system,sans-serif;max-width:260px;color:#141b2d;line-height:1.4;">' +
      '<div style="font-weight:700;font-size:15px;color:#0b1f4d;">' + escapeHtml(b.name) + '</div>' +
      '<div style="font-size:12px;color:#4b5563;margin-top:3px;">' + escapeHtml(b.subtitle) + '</div>' +
      '<div style="font-size:11px;color:#1f4fd8;margin-top:6px;font-family:monospace;">GPS: ' +
      b.lat.toFixed(6) + ', ' + b.lng.toFixed(6) + '</div>' +
      banner +
      '</div>'
    );
  }

  function createBuildingIcon(b) {
    const bg = b.id === "bld_design" ? "#1f4fd8" : "#0b1f4d";
    return window.L.divIcon({
      className: "mitaoe-map-pin-wrapper",
      html:
        '<div style="display:flex;flex-direction:column;align-items:center;transform:translate(-50%,-100%);">' +
        '<div style="width:34px;height:34px;border-radius:50%;background:' + bg + ';color:#ffffff;border:3px solid #ffffff;box-shadow:0 3px 10px rgba(15,23,42,0.35);display:flex;align-items:center;justify-content:center;font-family:system-ui,-apple-system,sans-serif;font-weight:800;font-size:12px;">' +
        escapeHtml(b.shortLabel) +
        '</div>' +
        '<div style="margin-top:3px;padding:2px 6px;border-radius:999px;background:rgba(15,23,42,0.85);color:#ffffff;font-family:system-ui,-apple-system,sans-serif;font-size:10px;font-weight:700;white-space:nowrap;box-shadow:0 1px 4px rgba(0,0,0,0.2);">' +
        escapeHtml(b.name) +
        '</div>' +
        '</div>',
      iconSize: [0, 0],
      iconAnchor: [0, 0],
      popupAnchor: [0, -38]
    });
  }

  function ensureLeafletLoaded() {
    if (window.L) {
      return Promise.resolve(window.L);
    }
    if (leafletLoadPromise) {
      return leafletLoadPromise;
    }

    leafletLoadPromise = new Promise(function (resolve, reject) {
      if (!document.querySelector('link[href*="leaflet.css"]')) {
        const css = document.createElement("link");
        css.rel = "stylesheet";
        css.href = "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css";
        document.head.appendChild(css);
      }

      const script = document.createElement("script");
      script.src = "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js";
      script.async = true;
      script.onload = function () {
        if (window.L) {
          resolve(window.L);
        } else {
          reject(new Error("Leaflet loaded without window.L"));
        }
      };
      script.onerror = function () {
        reject(new Error("Failed to load Leaflet library"));
      };
      document.head.appendChild(script);
    });

    return leafletLoadPromise;
  }

  function renderMapIntoContainer(container) {
    if (!container || !window.L) return;

    if (resizeObserver) {
      try {
        resizeObserver.disconnect();
      } catch (_) {}
      resizeObserver = null;
    }
    if (mapInstance) {
      try {
        mapInstance.remove();
      } catch (_) {}
      mapInstance = null;
    }

    container.innerHTML = "";
    const L = window.L;

    const streetLayer = L.tileLayer(
      "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
      {
        maxZoom: 20,
        attribution: "&copy; OpenStreetMap contributors"
      }
    );

    const satelliteLayer = L.tileLayer(
      "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
      {
        maxZoom: 20,
        attribution: "Tiles &copy; Esri"
      }
    );

    mapInstance = L.map(container, {
      center: [CAMPUS_CENTER.lat, CAMPUS_CENTER.lng],
      zoom: 18,
      layers: [streetLayer],
      zoomControl: true
    });

    L.control.layers(
      {
        "Street Map": streetLayer,
        "Satellite": satelliteLayer
      },
      null,
      { position: "topright" }
    ).addTo(mapInstance);

    VERIFIED_BUILDINGS.forEach(function (b) {
      const marker = L.marker([b.lat, b.lng], {
        icon: createBuildingIcon(b),
        title: b.name
      }).addTo(mapInstance);

      marker.bindPopup(buildPopupHtml(b, false));
      markersById[b.id] = marker;

      marker.on("click", function () {
        marker.setPopupContent(buildPopupHtml(b, false));
        marker.openPopup();
        if (typeof markerClickCallback === "function") {
          try {
            markerClickCallback(b.id);
          } catch (_) {}
        }
      });
    });

    if (typeof ResizeObserver === "function") {
      resizeObserver = new ResizeObserver(function () {
        if (mapInstance) {
          mapInstance.invalidateSize();
        }
      });
      resizeObserver.observe(container);
    }

    requestAnimationFrame(function () {
      if (mapInstance) mapInstance.invalidateSize();
    });
    setTimeout(function () {
      if (mapInstance) mapInstance.invalidateSize();
    }, 200);

    emitStatus("ready", "Interactive campus map loaded.");

    if (pendingFocus) {
      window.campusMapsBridge.focusBuilding(pendingFocus.id, pendingFocus.viaDesign);
      pendingFocus = null;
    }
  }

  window.campusMapsBridge = {
    isConfigured: function () {
      return true;
    },
    getStatus: function () {
      return sdkState;
    },
    registerCallbacks: function (onStatus, onMarkerClick) {
      statusCallback = onStatus;
      markerClickCallback = onMarkerClick;
    },
    mountMap: function (container) {
      pendingContainer = container;
      if (window.L) {
        renderMapIntoContainer(container);
        return;
      }

      emitStatus("loading", "Loading Campus Map...");
      ensureLeafletLoaded()
        .then(function () {
          if (pendingContainer) {
            renderMapIntoContainer(pendingContainer);
          }
        })
        .catch(function () {
          emitStatus(
            "load_error",
            "Unable to load OpenStreetMap tiles. Please check your internet connection and reload."
          );
        });
    },
    focusBuilding: function (buildingId, viaDesignForE) {
      const targetId = buildingId === "bld_e_building" ? "bld_design" : buildingId;
      const b = VERIFIED_BUILDINGS.find(function (x) {
        return x.id === targetId;
      });
      if (!b) return;
      const isViaDesign = !!viaDesignForE || buildingId === "bld_e_building";
      if (!mapInstance || !markersById[b.id]) {
        pendingFocus = { id: targetId, viaDesign: isViaDesign };
        return;
      }
      mapInstance.setView([b.lat, b.lng], 19, { animate: true });
      const marker = markersById[b.id];
      marker.setPopupContent(buildPopupHtml(b, isViaDesign));
      marker.openPopup();
    },
    resetCenter: function () {
      if (!mapInstance) return;
      mapInstance.closePopup();
      mapInstance.setView([CAMPUS_CENTER.lat, CAMPUS_CENTER.lng], 18, {
        animate: true
      });
    }
  };
})();
