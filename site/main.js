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

  // The bar's clock, 24-hour like crux's.
  const clock = document.querySelector(".clock");
  const tick = () => {
    const d = new Date();
    clock.textContent = String(d.getHours()).padStart(2, "0") + ":" + String(d.getMinutes()).padStart(2, "0");
    clock.dateTime = d.toISOString();
  };
  tick();
  setInterval(tick, 10000);

  // The workspace for the section in view lights up, and its name shows beside the numbers.
  const links = new Map($$(".ws a").map(a => [a.dataset.ws, a]));
  const name = document.querySelector(".ws-name");
  const sections = $$(".ws-section");
  const setActive = id => {
    links.forEach((a, key) => a.setAttribute("aria-current", key === id ? "true" : "false"));
    name.textContent = id ? links.get(id).title : "";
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
