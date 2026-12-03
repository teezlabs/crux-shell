(() => {
  const $$ = s => [...document.querySelectorAll(s)];

  // Copy buttons.
  $$("[data-copy]").forEach(b => b.addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(b.dataset.copy);
      b.textContent = "copied";
      b.classList.add("done");
      setTimeout(() => { b.textContent = "copy"; b.classList.remove("done"); }, 1500);
    } catch {}
  }));

  // The bar's clock, 24-hour like crux's, stacked hours over minutes on the vertical bar.
  const clock = document.querySelector(".clock");
  const [hh, mm] = [clock.querySelector(".h"), clock.querySelector(".m")];
  const tick = () => {
    const d = new Date();
    hh.textContent = String(d.getHours()).padStart(2, "0");
    mm.textContent = String(d.getMinutes()).padStart(2, "0");
    clock.dateTime = d.toISOString();
  };
  tick();
  setInterval(tick, 10000);

  // The workspace for the section in view lights up.
  const links = new Map($$(".ws a").map(a => [a.dataset.ws, a]));
  const sections = $$(".ws-section");
  const setActive = id => {
    links.forEach((a, key) => a.setAttribute("aria-current", key === id ? "true" : "false"));
  };
  const pick = () => {
    const line = innerHeight * 0.4;
    let current = "";
    for (const s of sections)
      if (s.getBoundingClientRect().top <= line) current = s.dataset.ws;
    setActive(current);
  };
  addEventListener("scroll", pick, { passive: true });
  pick();

  // Reveal frames on scroll; without JS or with reduced motion everything is simply visible.
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  document.documentElement.classList.add("js");
  const io = new IntersectionObserver(entries => entries.forEach(e => {
    if (!e.isIntersecting) return;
    e.target.classList.add("in");
    io.unobserve(e.target);
  }), { rootMargin: "0px 0px -8% 0px" });
  $$(".ws-section .frame, .ws-section .copy-col, .wide-copy").forEach(el => {
    el.classList.add("reveal");
    io.observe(el);
  });
})();
