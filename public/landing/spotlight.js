(function () {
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const finePointer = window.matchMedia("(pointer: fine)").matches;

  document.querySelectorAll("[data-spotlight]").forEach((section) => {
    const cursor = section.querySelector(".spotlight__cursor");
    let targetX = 0;
    let targetY = 0;
    let currentX = 0;
    let currentY = 0;
    let idlePhase = 0;
    let animationId = null;

    function render() {
      currentX += (targetX - currentX) * 0.075;
      currentY += (targetY - currentY) * 0.075;
      idlePhase += 0.014;

      const idleX = finePointer && Math.abs(targetX) < 0.02 ? Math.sin(idlePhase) * 0.04 : 0;
      const idleY = finePointer && Math.abs(targetY) < 0.02 ? Math.cos(idlePhase * 0.85) * 0.025 : 0;

      const px = currentX + idleX;
      const py = currentY + idleY;

      section.style.setProperty("--px", px.toFixed(4));
      section.style.setProperty("--py", py.toFixed(4));

      if (cursor && finePointer) {
        const rect = section.getBoundingClientRect();
        const cx = (px + 0.5) * rect.width;
        const cy = (py + 0.5) * rect.height;
        cursor.style.transform = `translate(${cx}px, ${cy}px) translate(-50%, -50%)`;
      }

      animationId = requestAnimationFrame(render);
    }

    function onMove(event) {
      const rect = section.getBoundingClientRect();
      targetX = (event.clientX - rect.left) / rect.width - 0.5;
      targetY = (event.clientY - rect.top) / rect.height - 0.5;
    }

    function onLeave() {
      targetX = 0;
      targetY = 0;
    }

    if (reducedMotion) {
      section.style.setProperty("--px", "0");
      section.style.setProperty("--py", "0");
      return;
    }

    if (finePointer) {
      section.addEventListener("mousemove", onMove);
      section.addEventListener("mouseleave", onLeave);
      render();
    } else {
      section.classList.add("spotlight--touch");

      section.addEventListener(
        "scroll",
        () => {
          const max = section.scrollWidth - section.clientWidth;
          if (max <= 0) return;
          const touchX = (section.scrollLeft / max - 0.5) * 0.6;
          section.style.setProperty("--px", touchX.toFixed(4));
          section.style.setProperty("--py", "0");
        },
        { passive: true }
      );
    }

    window.addEventListener(
      "beforeunload",
      () => {
        if (animationId) cancelAnimationFrame(animationId);
        section.removeEventListener("mousemove", onMove);
        section.removeEventListener("mouseleave", onLeave);
      },
      { once: true }
    );
  });
})();
