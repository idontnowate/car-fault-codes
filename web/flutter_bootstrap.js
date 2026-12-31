{{flutter_js}}
{{flutter_build_config}}

// The first visit downloads a few megabytes, so the page shows that it is on its way.
(() => {
  const wait = document.getElementById('wait');
  const step = (percent) => { wait.querySelector('i').style.width = percent + '%'; };
  const failed = (error) => {
    console.error(error);
    wait.querySelector('small').textContent = 'ما اكتمل التحميل. حدّث الصفحة وجرّب مرة ثانية.';
  };
  step(20);
  _flutter.loader.load({
    onEntrypointLoaded: async (engine) => {
      try {
        step(55);
        const app = await engine.initializeEngine();
        step(90);
        await app.runApp();
        // the opening animation follows on the same ground
        step(100);
        wait.style.opacity = 0;
        setTimeout(() => wait.remove(), 450);
      } catch (error) { failed(error); }
    },
  }).catch(failed);
})();
