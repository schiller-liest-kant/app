

//create the height of all vertical lines according to the milestone 
document.querySelectorAll('.tei-note.vertical.line').forEach(noteEl => {
  const targetId = noteEl.getAttribute('data-target').replace('#', '');
  const endEl = document.getElementById(targetId + '_end');
  const startEl = document.getElementById(targetId);
  
  if (startEl && endEl) {
    const height = endEl.getBoundingClientRect().top - 
                   startEl.getBoundingClientRect().top;
    noteEl.style.height = height + 'px';
  }
});

// Handle editorial notes: hide text by default and make expandable with arrow
document.querySelectorAll('.tei-note[data-type="editorial"]').forEach(note => {
  const text = note.textContent.trim();
  if (text) {
    // Create arrow and hidden text container
    const arrow = document.createElement('span');
    arrow.className = 'editorial-arrow';
    arrow.style.cursor = 'pointer';
    arrow.style.marginRight = '5px';
    // SVG for down arrow (smaller)
    const svgDown = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="2 2 20 20"><path fill="currentColor" d="M11 5v11.17l-4.88-4.88c-.39-.39-1.03-.39-1.42 0a.996.996 0 0 0 0 1.41l6.59 6.59c.39.39 1.02.39 1.41 0l6.59-6.59a.996.996 0 1 0-1.41-1.41L13 16.17V5c0-.55-.45-1-1-1s-1 .45-1 1"/></svg>';
    // SVG for up arrow (smaller)
    const svgUp = '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="2 2 20 20"><path fill="currentColor" d="M13 19V7.83l4.88 4.88c.39.39 1.03.39 1.42 0a.996.996 0 0 0 0-1.41l-6.59-6.59a.996.996 0 0 0-1.41 0l-6.6 6.58a.996.996 0 1 0 1.41 1.41L11 7.83V19c0 .55.45 1 1 1s1-.45 1-1"/></svg>';
    arrow.innerHTML = svgDown;
    
    const hiddenText = document.createElement('span');
    hiddenText.className = 'editorial-text';
    hiddenText.textContent = text;
    hiddenText.style.display = 'none';
    
    // Clear the note and append arrow and hidden text
    note.textContent = '';
    note.appendChild(arrow);
    note.appendChild(hiddenText);
    
    // Add click event to toggle
    arrow.addEventListener('click', () => {
      if (hiddenText.style.display === 'none') {
        hiddenText.style.display = 'block';
        arrow.innerHTML = svgUp;
        hiddenText.classList.add('expanded');
      } else {
        hiddenText.style.display = 'none';
        arrow.innerHTML = svgDown;
        hiddenText.classList.remove('expanded');
      }
    });
  }
});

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

// Close the page nav dropdown after a link click
var pageNav = document.getElementById('nav-page');
if (pageNav) {
  pageNav.addEventListener('click', function(event) {
    if (event.target.closest('#nav-page #dropdown > a')) {
      window.requestAnimationFrame(function() {
        pageNav.classList.add('closing');
      });
      window.setTimeout(function() {
        pageNav.classList.remove('closing');
      }, 250);
    }
  });
}

// Show "back to top" button after scrolling down a bit
const buttonUp = document.getElementById('button-up');
if (buttonUp) {
  const showAfterPx = 5000;
  const toggleButton = () => {
    buttonUp.classList.toggle('show', window.scrollY > showAfterPx);
  };
  window.addEventListener('scroll', toggleButton, { passive: true });
  toggleButton();

  buttonUp.addEventListener('click', () => {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  });
}
