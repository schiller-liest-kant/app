(() => {
    const main = document.querySelector("main");
    if (!main || document.querySelector(".margin-notes")) return;

    const aside = document.createElement("aside");
    aside.className = "margin-notes";
    const list = document.createElement("div");
    list.className = "margin-note-list";
    const marks = document.createElement("div");
    marks.className = "margin-marks";
    marks.setAttribute("aria-hidden", "true");
    aside.append(marks, list);

    const editionPage = Boolean(document.getElementById("nav-edition"));
    const writingMaterials = new Map([
        ["#FS1", "Braune Tinte"],
        ["#FS2", "Bleistift"],
        ["#FS3", "Bleistift und Tinte"]
    ]);
    const entries = [];
    const lines = [];
    let disclosureCount = 0;
    let renderedRows = [];
    let layoutFrame = 0;

    function resolveTarget(reference) {
        return document.getElementById(reference?.trim().replace(/^#/, "") || "");
    }

    function createDisclosure(label, contents, panelTag = "div") {
        const button = document.createElement("button");
        button.type = "button";
        button.append(label);
        const panel = document.createElement(panelTag);
        panel.className = "margin-note-text";
        panel.id = `margin-note-text-${++disclosureCount}`;
        panel.hidden = true;
        panel.append(...contents);
        button.setAttribute("aria-controls", panel.id);
        button.setAttribute("aria-expanded", "false");

        button.addEventListener("click", () => {
            panel.hidden = !panel.hidden;
            button.setAttribute("aria-expanded", String(!panel.hidden));
            scheduleLayout();
        });
        return { button, panel };
    }

    for (const footnote of main.querySelectorAll('span.tei-note[data-type="footnote"][data-n]')) {
        const heading = document.createElement("strong");
        heading.className = "margin-footnote-label";
        heading.textContent = `Fußnote ${footnote.dataset.n}`;
        const { button, panel } = createDisclosure(footnote.dataset.n, [heading, ...footnote.childNodes]);
        button.className = "margin-footnote-toggle";
        button.setAttribute("aria-label", heading.textContent);
        footnote.append(button);
        entries.push({ anchor: footnote, panel });
    }

    if (editionPage) {
        addManuscriptNotes();
        for (const note of main.querySelectorAll('.tei-note[data-type="editorial"]')) {
            if (note.closest("[hidden], .tei-ptr")) continue;

            const { button, panel } = createDisclosure("", [...note.childNodes], "span");
            button.className = "margin-annotation-toggle";
            button.setAttribute("aria-label", "Editorische Anmerkung");
            panel.className = "editorial-text";
            note.append(button, panel);
        }
        justifyPrintedLines();
        addFacsimilePreviews();
    }
    if (!entries.length && !lines.length) return;

    aside.setAttribute("aria-label", editionPage ? "Anmerkungen Schillers und Faksimile-Vorschauen" : "Fußnoten");
    main.after(aside);
    scheduleLayout();
    new ResizeObserver(scheduleLayout).observe(main);
    window.addEventListener("resize", scheduleLayout);
    window.addEventListener("load", scheduleLayout, { once: true });
    document.fonts?.ready.then(scheduleLayout);

    function addFacsimilePreviews() {
        for (const image of main.querySelectorAll(".tei-pb > a[href] > img")) {
            const link = image.parentElement;
            const page = link.textContent.trim();
            const { button, panel } = createDisclosure(page, [image], "a");
            button.className = "margin-facsimile-toggle";
            button.setAttribute("aria-label", `Faksimile-Vorschau für Seite ${page}`);
            button.title = "Faksimile-Vorschau";
            panel.className = "margin-facsimile-preview";
            panel.href = link.href;
            panel.target = "_blank";
            panel.rel = "noopener";
            panel.setAttribute("aria-label", `Digitalisat zu Seite ${page} in neuem Tab öffnen`);
            image.title = "Digitalisat beim DLA Marbach öffnen";
            image.addEventListener("load", scheduleLayout);
            image.addEventListener("error", scheduleLayout);
            link.replaceWith(button);
            entries.push({ anchor: button, panel });

            // The preview is in the margin, but follows its button in keyboard navigation.
            button.addEventListener("keydown", event => {
                if (event.key === "Tab" && !event.shiftKey && !panel.hidden) {
                    event.preventDefault();
                    panel.focus();
                }
            });
            panel.addEventListener("keydown", event => {
                if (event.key === "Tab" && event.shiftKey) {
                    event.preventDefault();
                    button.focus();
                }
            });
        }
    }

    function justifyPrintedLines() {
        const printedFootnote = '.tei-note[data-type="fn"]';
        for (const block of main.querySelectorAll(`p, ${printedFootnote}`)) {
            if (block.classList.contains("tei-justify-lines")) continue;

            // A printed footnote can sit inside a paragraph but has its own lines.
            const note = block.closest(printedFootnote);
            const lastBreak = [...block.querySelectorAll("br:has(+ .tei-lb)")].findLast(
                lineBreak => lineBreak.closest(printedFootnote) === note && !lineBreak.closest("[hidden]")
            );
            if (!lastBreak) continue;

            const range = document.createRange();
            range.selectNodeContents(block);
            range.setStartAfter(lastBreak);
            const finalLine = document.createElement("span");
            finalLine.className = "tei-final-line";
            finalLine.append(range.extractContents());

            // A break inside inline markup can split an element that carries an ID.
            for (const element of finalLine.querySelectorAll("[id]")) {
                if (document.getElementById(element.id)) element.removeAttribute("id");
            }
            lastBreak.hidden = true;
            block.append(finalLine);
            block.classList.add("tei-justify-lines");
        }
    }

    function addAnnotationTooltip(element, material) {
        const expandable = element.hasAttribute("aria-expanded");
        if (!material && !expandable) return;

        const tooltip = document.createElement("span");
        tooltip.className = "tei-hover-box annotation-tooltip";
        tooltip.setAttribute("aria-hidden", "true");
        tooltip.textContent = material ?? "";
        if (expandable && material) element.setAttribute("aria-description", material);
        element.append(tooltip);
    }

    function addManuscriptNotes() {
        const noteSelector = "span.tei-note[data-hand][data-target]";
        const notes = new Map();
        for (const note of main.querySelectorAll("span.tei-note[data-hand]")) {
            const anchor = resolveTarget(note.dataset.target);
            if (!anchor || !main.contains(anchor)) {
                const material = writingMaterials.get(note.dataset.hand);
                if (material && !note.title) note.title = material;
                continue;
            }

            // The export may include the same note inline and inside its milestone.
            const key = note.dataset.n
                ? JSON.stringify([anchor.id, note.dataset.n, note.dataset.hand])
                : note;
            if (!notes.has(key)) notes.set(key, { anchor, copies: [] });
            notes.get(key).copies.push(note);
        }

        for (const { anchor, copies } of notes.values()) {
            const source = copies.find(note => note.parentElement === anchor) ?? copies[0];
            const material = writingMaterials.get(source.dataset.hand);
            const caption = source.cloneNode(true);
            // Nested manuscript notes already have their own margin entries.
            for (const nested of caption.querySelectorAll(noteSelector)) nested.remove();
            const excerpts = [...caption.querySelectorAll(
                '.tei-note[data-type="editorial"], .tei-ptr .tei-note[data-resp="#NS"]:not([data-type])'
            )];
            for (const excerpt of excerpts) excerpt.remove();

            if (source.matches(".vertical-line, .vertical.line")) {
                addVerticalMark(source, anchor);
            }

            if (excerpts.length) {
                if (!caption.textContent.trim()) caption.textContent = "Anmerkung";
                const { button, panel } = createDisclosure(caption, excerpts);
                button.className = "margin-annotation-toggle";
                button.setAttribute("aria-label", caption.textContent.replace(/\s+/g, " ").trim());
                addAnnotationTooltip(button, material);
                entries.push({ anchor, label: button, panel });
            } else if (caption.textContent.trim()) {
                addAnnotationTooltip(caption, material);
                entries.push({ anchor, label: caption });
            }

            for (const copy of copies) copy.hidden = true;
        }
    }

    function addVerticalMark(note, start) {
        const end = resolveTarget(start.getAttribute("data-spanTo")) ?? resolveTarget(start.id + "_end");
        if (!end || !main.contains(end)) return;

        const material = writingMaterials.get(note.dataset.hand);
        const sides = note.dataset.place?.split(/\s+/).filter(side => side === "left" || side === "right");
        for (const side of sides?.length ? sides : ["right"]) {
            const mark = document.createElement("span");
            mark.className = "margin-line";
            mark.dataset.hand = note.dataset.hand;
            mark.dataset.side = side;
            if (material) mark.title = material;
            marks.append(mark);
            lines.push({ mark, start, end });
        }
    }

    function scheduleLayout() {
        if (aside.isConnected && !layoutFrame) layoutFrame = requestAnimationFrame(layout);
    }

    function layout() {
        layoutFrame = 0;
        const origin = list.getBoundingClientRect().top;
        const positions = entries.map(entry => ({
            entry,
            top: entry.anchor.getBoundingClientRect().top - origin
        })).sort((a, b) => a.top - b.top);

        const groups = [];
        for (const { entry, top } of positions) {
            const last = groups.at(-1);
            if (last && top - last.top < 2) {
                last.entries.push(entry);
            } else {
                groups.push({ top, entries: [entry] });
            }
        }

        const sameGroups = groups.length === renderedRows.length && groups.every((group, index) => {
            const previous = renderedRows[index].entries;
            return group.entries.length === previous.length &&
                group.entries.every((entry, index) => entry === previous[index]);
        });
        if (!sameGroups) {
            const focused = list.contains(document.activeElement) ? document.activeElement : null;
            renderedRows = groups.map(group => {
                const row = document.createElement("div");
                row.className = "margin-note-row";
                const labels = group.entries.filter(entry => entry.label).map(entry => entry.label);
                if (labels.length) {
                    const line = document.createElement("div");
                    line.className = "margin-note-labels";
                    line.append(...labels);
                    row.append(line);
                }
                row.append(...group.entries.filter(entry => entry.panel).map(entry => entry.panel));
                return { row, entries: group.entries };
            });
            list.replaceChildren(...renderedRows.map(group => group.row));
            focused?.focus({ preventScroll: true });
        }

        // Keep later rows in the document flow when an earlier note grows.
        const heights = renderedRows.map(({ row }) => row.getBoundingClientRect().height);
        let bottom = 0;
        let gap = 0;
        for (const [index, { row }] of renderedRows.entries()) {
            const height = heights[index];
            const top = height ? Math.max(groups[index].top, bottom + gap) : bottom;
            row.style.marginTop = `${top - bottom}px`;
            if (height) {
                bottom = top + height;
                gap = 4;
            }
        }

        for (const { mark, start, end } of lines) {
            const first = start.getBoundingClientRect();
            const last = end.getBoundingClientRect();
            mark.style.top = `${first.top - origin}px`;
            mark.style.height = `${Math.max(first.height, last.bottom - first.top)}px`;
        }
    }
})();

// Add hover box for .tei-corr and .tei-sic
document.querySelectorAll('.tei-corr, .tei-sic').forEach(function(span) {
  // Only add if not already present
  if (!span.querySelector('.tei-hover-box')) {
    var box = document.createElement('span');
    box.className = 'tei-hover-box';
    box.textContent = span.classList.contains('tei-corr') ? 'korrigierter Druckfehler' : 'sic';
    span.appendChild(box);
  }
});

// Draw the reference paths provided by the reading-map transformation.
(() => {
    const canvas = document.getElementById("reading-map-canvas");
    const paths = document.getElementById("reading-map-paths");
    const context = canvas?.getContext("2d");
    if (!context || !paths) return;

    const style = getComputedStyle(canvas);
    const edges = Array.from(paths.content.children, ({ dataset }) => ({
        from: dataset.from,
        to: dataset.to,
        path: new Path2D(dataset.path),
        x: Number(dataset.x),
        y: Number(dataset.y),
        color: style.getPropertyValue(`--${dataset.hand}`).trim()
    }));
    const width = canvas.width;
    const height = canvas.height;
    const density = window.devicePixelRatio || 1;
    canvas.width = Math.round(width * density);
    canvas.height = Math.round(height * density);
    context.setTransform(canvas.width / width, 0, 0, canvas.height / height, 0, 0);

    function draw(page) {
        const hasReferences = edges.some(edge => page === edge.from || page === edge.to);
        context.clearRect(0, 0, width, height);
        for (const edge of edges) {
            const highlighted = page === edge.from || page === edge.to;
            context.globalAlpha = hasReferences ? (highlighted ? 0.95 : 0.12) : 0.4;
            context.strokeStyle = edge.color;
            context.lineWidth = highlighted ? 1.5 : 0.85;
            context.stroke(edge.path);
        }
        for (const edge of edges) {
            const highlighted = page === edge.from || page === edge.to;
            context.globalAlpha = hasReferences && !highlighted ? 0.25 : 0.95;
            context.fillStyle = edge.color;
            context.beginPath();
            context.arc(edge.x, edge.y, highlighted ? 2 : 1.5, 0, 2 * Math.PI);
            context.fill();
        }
    }

    canvas.hidden = false;
    draw();
    canvas.parentElement.addEventListener("pointerover", event => {
        draw(event.target.closest("[data-map-page]")?.dataset.mapPage);
    });
    canvas.parentElement.addEventListener("pointerleave", () => draw());
})();
