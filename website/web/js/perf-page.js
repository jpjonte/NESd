(function () {
  var root = document.getElementById('perf-chart');

  function empty() {
    root.innerHTML = '<div class="perf-card perf-empty">No benchmark data</div>';
  }

  fetch('/performance/perf.json')
    .then(function (response) {
      if (!response.ok) {
        throw new Error(response.status);
      }

      return response.json();
    })
    .then(null, function () {
      empty();

      return null;
    })
    .then(function (data) {
      if (!data) {
        return;
      }

      NesdPerfChart.mount(root, data, {
        layout: 'featured',
        featuredRom: 'nrom_1942',
        defaultMetric: 'fps_flatout',
        addSeries: false,
        normalize: false,
        setupMarkers: false,
        setupToggle: true,
        releaseMarkers: true,
        headline: true,
        romTitles: {nrom_1942: '1942'},
        machineNotes: {kuma: 'AMD Ryzen 7 5800X, Arch Linux'},
      });
    });
})();
