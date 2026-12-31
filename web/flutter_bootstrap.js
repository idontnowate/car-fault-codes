{{flutter_js}}
{{flutter_build_config}}

// The page plays the opening animation (index.html) while the app downloads and starts behind it.
(() => {
  const wait = document.getElementById('wait'), bar = wait.querySelector('i');
  const step = (part) => {
    bar.style.transitionDuration = '.4s';
    bar.style.transform = `scaleX(${part})`;
  };
  const failed = (error) => {
    console.error(error);
    wait.querySelector('small').textContent = 'ما اكتمل التحميل. حدّث الصفحة وجرّب مرة ثانية.';
  };
  // the last piece of the animation to arrive, but never longer than this
  const drawn = Promise.race([wait.querySelector('.line').getAnimations?.()[0]?.finished, new Promise((then) => setTimeout(then, 1500))]).catch(() => {});

  // the app calls this when its first screen is drawn
  window.kashifReady = async () => {
    window.kashifReady = undefined;
    step(1);
    await drawn;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      wait.style.opacity = 0;
      wait.style.pointerEvents = 'none';
      setTimeout(() => wait.remove(), 260);
    }));
  };

  // moves slowly on its own, so that it never seems stuck
  requestAnimationFrame(() => { bar.style.transform = 'scaleX(.6)'; });
  _flutter.loader.load({
    config: { suppressMultithreadingWarning: true }, // GitHub Pages cannot send the headers that would allow it
    onEntrypointLoaded: async (engine) => {
      try {
        step(.75);
        const app = await engine.initializeEngine();
        step(.9);
        await app.runApp();
      } catch (error) { failed(error); }
    },
  }).catch(failed);

  // what the app asks for once it runs, downloaded beside it instead of after it
  const fonts = ['IBMPlexSansArabic-Regular', 'IBMPlexSansArabic-Medium', 'IBMPlexSansArabic-SemiBold', 'IBMPlexSansArabic-Bold', 'IBMPlexMono-Medium', 'IBMPlexMono-SemiBold'];
  const tables = ['generic', 'other', 'bmw', 'chrysler', 'ford', 'geo', 'gm', 'honda', 'hyundai', 'jaguar', 'mazda', 'mercedes', 'mitsubishi', 'nissan', 'subaru', 'suzuki', 'toyota', 'volkswagen'];
  for (const file of [
    'FontManifest.json', 'fonts/MaterialIcons-Regular.otf', 'fonts/fallback/Roboto-Regular.ttf', ...fonts.map((f) => `assets/fonts/${f}.ttf`),
    'assets/db/kb.json', ...tables.map((t) => `assets/db/codes_${t}.json`),
  ]) {
    document.head.append(Object.assign(document.createElement('link'), { rel: 'preload', as: 'fetch', crossOrigin: 'anonymous', fetchPriority: 'low', href: `assets/${file}` }));
  }
})();
