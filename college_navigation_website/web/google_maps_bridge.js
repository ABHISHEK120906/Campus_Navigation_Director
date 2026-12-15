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
  let infoWindow = null;
  const markersById = {};
  let sdkState = "idle"; // idle | loading | ready | unconfigured | auth_error | load_error
  let statusCallback = null;
  let markerClickCallback = null;
  let pendingContainer = null;
  let pendingFocus = null;

  function getApiKey() {
    const cfg = window.CAMPUS_MAPS_CONFIG;
    if (!cfg || !cfg.apiKey) return "";
    const key = String(cfg.apiKey).trim();
    if (!key || key === "YOUR_GOOGLE_MAPS_API_KEY") return "";
    return key;
  }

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

  function openInfoForBuilding(b, viaDesignForE) {
    if (!mapInstance || !infoWindow || !markersById[b.id]) return;
    const banner = viaDesignForE
      ? '<div style="margin-top:8px;padding:8px 10px;border-radius:6px;background:#fff7e6;border-left:4px solid #f5a623;color:#5c3d00;font-size:12px;"><strong>Navigating to E Building?</strong><br/>E Building can only be accessed through Design Building. Enter here to reach E Wing rooms.</div>'
      : (b.note
          ? '<div style="margin-top:8px;padding:8px 10px;border-radius:6px;background:#fff7e6;border-left:4px solid #f5a623;color:#5c3d00;font-size:12px;">' + escapeHtml(b.note) + '</div>'
          : "");

    const html =
      '<div style="font-family:system-ui,-apple-system,sans-serif;max-width:260px;color:#141b2d;line-height:1.4;">' +
      '<div style="font-weight:700;font-size:15px;color:#0b1f4d;">' + escapeHtml(b.name) + '</div>' +
      '<div style="font-size:12px;color:#4b5563;margin-top:3px;">' + escapeHtml(b.subtitle) + '</div>' +
      '<div style="font-size:11px;color:#1f4fd8;margin-top:6px;font-family:monospace;">GPS: ' +
      b.lat.toFixed(6) + ', ' + b.lng.toFixed(6) + '</div>' +
      banner +
      '</div>';

    infoWindow.setContent(html);
    infoWindow.open({ anchor: markersById[b.id], map: mapInstance });
  }

  function renderMapIntoContainer(container) {
    if (!container || !window.google || !window.google.maps) return;
    mapInstance = new window.google.maps.Map(container, {
      center: CAMPUS_CENTER,
      zoom: 18,
      mapTypeControl: true,
      streetViewControl: false,
      fullscreenControl: true,
      zoomControl: true
    });
    infoWindow = new window.google.maps.InfoWindow();

    VERIFIED_BUILDINGS.forEach(function (b) {
      const marker = new window.google.maps.Marker({
        position: { lat: b.lat, lng: b.lng },
        map: mapInstance,
        title: b.name,
        label: {
          text: b.shortLabel,
          color: "#ffffff",
          fontWeight: "bold",
          fontSize: "12px"
        }
      });
      markersById[b.id] = marker;
      marker.addListener("click", function () {
        openInfoForBuilding(b, false);
        if (typeof markerClickCallback === "function") {
          try {
            markerClickCallback(b.id);
          } catch (_) {}
        }
      });
    });

    if (pendingFocus) {
      window.campusMapsBridge.focusBuilding(pendingFocus.id, pendingFocus.viaDesign);
      pendingFocus = null;
    }
  }

  window.gm_authFailure = function () {
    emitStatus(
      "auth_error",
      "Google Maps authentication failed. Check that Maps JavaScript API is enabled and your HTTP referrer restrictions allow this origin."
    );
  };

  window.__campusMapsReady = function () {
    emitStatus("ready", "Google Maps loaded.");
    if (pendingContainer) {
      renderMapIntoContainer(pendingContainer);
    }
  };

  window.campusMapsBridge = {
    isConfigured: function () {
      return getApiKey().length > 0;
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
      const key = getApiKey();
      if (!key) {
        emitStatus(
          "unconfigured",
          "Google Maps API key is not configured. Copy web/maps_config.example.js to web/maps_config.js and add a valid Maps JavaScript API key."
        );
        return;
      }

      if (window.google && window.google.maps) {
        emitStatus("ready", "Google Maps loaded.");
        renderMapIntoContainer(container);
        return;
      }

      if (sdkState === "loading") {
        return;
      }

      emitStatus("loading", "Loading Google Maps...");
      const script = document.createElement("script");
      script.src =
        "https://maps.googleapis.com/maps/api/js?key=" +
        encodeURIComponent(key) +
        "&callback=__campusMapsReady";
      script.async = true;
      script.defer = true;
      script.onerror = function () {
        emitStatus(
          "load_error",
          "Unable to load Google Maps JavaScript API. Check your internet connection or API configuration."
        );
      };
      document.head.appendChild(script);
    },
    focusBuilding: function (buildingId, viaDesignForE) {
      const targetId = buildingId === "bld_e_building" ? "bld_design" : buildingId;
      const b = VERIFIED_BUILDINGS.find(function (x) {
        return x.id === targetId;
      });
      if (!b) return;
      if (!mapInstance) {
        pendingFocus = { id: targetId, viaDesign: !!viaDesignForE || buildingId === "bld_e_building" };
        return;
      }
      mapInstance.panTo({ lat: b.lat, lng: b.lng });
      mapInstance.setZoom(19);
      openInfoForBuilding(b, !!viaDesignForE || buildingId === "bld_e_building");
    },
    resetCenter: function () {
      if (!mapInstance) return;
      if (infoWindow) infoWindow.close();
      mapInstance.panTo(CAMPUS_CENTER);
      mapInstance.setZoom(18);
    }
  };
})();

