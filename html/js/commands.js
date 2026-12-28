var sectionStyleDefault = "with-bars"; //from custom.css, otherwise with-bar
var sectionStyleName    = ""; //from custom.css
var sectionStyleLabel = "with-bars"; //from custom.css

var currentColumn = 0;
var pageIsEmpty = true;

function write(html) {
  pageIsEmpty = false;
  return document.write(html);
}

function prepareTable(input) {
  const splitByAnd = input.split('&&');
  const result = splitByAnd.map(substring => substring.split("||"));
  const maxLength = Math.max(...result.map(subArray => subArray.length));
 
  const paddedResult = result.map(subArray => {
    while (subArray.length < maxLength) {
      subArray.push('');
    }
    return subArray;
  });

  return paddedResult;
}

function textPrimary(txt) {
  return write(`<p class="primary-text">${txt}</p>`);
};

function textSecondary(txt) {
  return write(`<p class="secondary-text">${txt}</p>`);
};

function textPrimaryIndent(txt) {
  return write(`<p class="primary-text indented">${txt}</p>`);
};

function textSecondaryIndent(txt) {
  return write(`<p class="secondary-text indented">${txt}</p>`);
};

function newLinePrimary() {
  return textPrimary(`<br>`);
};

function newLineSecondary() {
  return textSecondary(`<br>`);
};

function alternateBold(delimiter, ...strings) {
  let html = '';

  for (let i = 0; i < strings.length; i++) {
    if (i % 2 === 0) {
      html += `<span class="bold">${strings[i]}</span>`; 
    } else {
      html += ` ${strings[i]}`;
      if (i < strings.length - 1) {html += `${delimiter} `};
    }
  }

  return textPrimary(html);
}

// Code related to the display of the different sections.

function sectionGeneric(content) {
  write(`</section><section>${content}`);
};

function sectionNewColumn(content) {
  if (pageIsEmpty) { // nothing to break away from.
    return sectionGeneric(content);
  }
  currentColumn += 1;
  if (currentColumn == 1) {
    write(`</section></div><div class="column"><section>${content}`);
  } else {
    write(`</section></div></div></div><div class="page"><div class="columns"><div class="column"><section>${content}`);
    currentColumn = 0;
  };
};

function sectionHead(txt) {
  return `<h1 class="${sectionStyleDefault}">${txt}</h1>`;
};

function sectionHeadName(txt) {
  return `<h1 class="${sectionStyleName}">${txt}</h1>`;
};

function sectionHeadLabel(lbl, txt) {
  return `<h1 class="${sectionStyleLabel}"><span class="fixed-width">${lbl}</span>${txt}</h1>`;
};

function section(content) {
  return sectionGeneric(sectionHead(content));
};

function sectionName(content) {
  return sectionNewColumn(sectionHeadName(content));
};

function sectionLabel(label, content) {
  return sectionGeneric(sectionHeadLabel(label, content));
};

function sectionBreak(content) {
  return sectionNewColumn(sectionHead(content));
};

function sectionBreakLabel(label, content) {
  return sectionNewColumn(sectionHeadLabel(label, content));
};

//

function specialAbility(name, content) {
  return textSecondary(`<span class="bold">${name}</span> ${content}`);
}

// Related to Spells and SLAs

function spellGeneric(content) {
  write(`<p class="spell-style">${content}</p>`)
}

function spellDaily(lvl, freq, list) {
  return spellGeneric(`<span class="bold">${lvl}</span> (${freq}) – <span class="italics">${list}</span>`)
}

function spellPrepared(lvl, list) {
  return spellGeneric(`<span class="bold">${lvl}</span> – <span class="italics">${list}</span>`)
}

function spellLikeAbility(freq, list) {
  return spellGeneric(`${freq} – <span class="italics">${list}</span>`)
}

// Code related to the display of the various tables.

// The cells of a row: name, total, =, and all bonuses.
function savesCells(row) {
  const [name, total, ...bonuses] = row;
  return `<td>${name}</td><td>${total ?? ''}</td><td>${name && '='}</td><td>${bonuses.join('</td><td>&nbsp;')}</td>`;
}

function hpSavesTable(hp1, hp2, hp3, tableIn) {
  const tableArray = prepareTable(tableIn);
  const hp = [['hp&nbsp;', hp1], ['', hp2], ['', hp3]];
  while (tableArray.length < hp.length) { // the hp needs three rows.
    tableArray.push(tableArray[0].map(() => ''));
  }
  const rows = tableArray.map((row, k) => {
    const [label, value] = hp[k] ?? ['', ''];
    return `<tr>${savesCells(row)}<td>${label}</td><td>${value}</td></tr>`;
  });
  return write(`<div><table class="table-hp-save">${rows.join('')}</table></div>`);
};

function savesTable(tableIn) {
  const rows = prepareTable(tableIn).map(row => `<tr>${savesCells(row)}</tr>`);
  return write(`<div><table class="table-save">${rows.join('')}</table></div>`);
};

function attackTable(type, txt, tableIn) {
  const tableArray = prepareTable(tableIn);
  const tableContent = `
  <span class="bold">${type}</span> ${txt} <br>
  <table class="table-attack"><tr><td>
  ${(tableArray.map(x => x.join('</td><td>'))).join("</td></tr><tr><td>")}
  </td></tr></table>`;
  return write(`<div>${tableContent}</div>`);
};

function abilityScoreTable(tableIn) {
  const rows = prepareTable(tableIn).map(([name, modifier, score, ...rest]) =>
    `<tr><td><span class="bold">${name}</span></td><td>(${modifier ?? ''})</td><td>${score ?? ''}</td><td>=</td><td>${rest.join('</td><td>&nbsp;')}</td></tr>`);
  return write(`<div><table class="table-ability">${rows.join('')}</table></div>`);
};

function featLine(level, name, content) {
  return write(`<p class="secondary-text feat-line"><span class="fixed-width">${level}</span><span class="bold">${name}</span> ${content}</p>`);
};

function featsTable(tableIn) {
  const tableArray = prepareTable(tableIn);
  const tableContent = `<table class="table-feats"><tr><td>
  ${(tableArray.map(x => x[0] + '</td><td><span class="bold">' + (x[1] ?? '') + '</span> ' + (x[2] ?? ''))).join('</td></tr><tr><td>')}
  </td></tr></table>`;
  return write(`<div>${tableContent}</div>`);
};

function skillTable(tableIn) {
  const tableArray = prepareTable(tableIn);
  const tableContent = `<table class="table-skill"><tr>
  <td></td><td>Skill</td><td></td><td>=</td><td>rnk</td><td>cs</td><td>abl</td><td>misc</td>
  </tr><tr><td>
  ${(tableArray.map(x => x.splice(0,3).join('</td><td>') + '</td><td>=</td><td>' + x.join('</td><td>') )).join('</td></tr><tr><td>')}
  </td></tr></table>`;
  return write(`<div>${tableContent}</div>`);
};

function inventoryTable(label, tableIn) {
  const tableArray = prepareTable(tableIn);
  const tableContent = `
  <table class="table-inventory">
  <tr><td><span class="bold">${label}</span></td><td><span class="italics">cost</span></td><td><span class="italics">weight</span></td></tr><tr><td>
  ${(tableArray.map(x => x.join('</td><td>'))).join('</td></tr><tr><td>')}
  </td></tr></table>`;  
  return write(`<div>${tableContent}</div>`);
};