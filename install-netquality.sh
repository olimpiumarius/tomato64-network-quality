#!/bin/sh
mkdir -p /tmp/mnt/sda1/custom-themes
cat << 'HTML' > /www/status-netquality.asp
<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01//EN" "http://w3.org">
<html>
<head>
<meta http-equiv="content-type" content="text/html;charset=utf-8">
<meta name="robots" content="noindex,nofollow">
<title>[<% ident(); %>] Status: Network Quality</title>
<link rel="stylesheet" type="text/css" href="tomato.css">
<% css(); %>
<script type="text/javascript" src="tomato.js"></script>
<style>
.nq-grid-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 16px; }
@media (max-width: 900px) { .nq-grid-3 { grid-template-columns: 1fr; } }
.nq-card { background: var(--tomato-panel-background, #161b22); border: 1px solid rgba(128,128,128,0.28); border-radius: 12px; padding: 18px 20px; display: flex; flex-direction: column; justify-content: space-between; color: var(--tomato-color, #e6edf3); }
.nq-inner { background: var(--tomato-background, #0d1117); border: 1px solid rgba(128,128,128,0.25); border-radius: 10px; padding: 22px; text-align: center; }
.nq-big { font-size: 36px; font-weight: 800; color: var(--tomato-color, #f0f6fc); line-height: 1.1; }
.nq-badge { font-size: 15px; font-weight: 700; color: #00d0b6; margin-left: 10px; }
.nq-sub { font-size: 11px; color: #8b949e; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; }
.nq-row { display: flex; justify-content: space-between; align-items: center; margin: 6px 0; font-size: 13px; color: var(--tomato-color, #c9d1d9); }
.nq-val { color: #00d0b6; font-weight: 600; min-width: 65px; text-align: right; }
.nq-seg { display: grid; grid-template-columns: repeat(30, 1fr); gap: 3px; height: 10px; margin-bottom: 8px; }
.nq-seg-lg { display: grid; grid-template-columns: repeat(30, 1fr); gap: 3px; height: 13px; margin-bottom: 8px; }
.nq-stats3 { display: flex; justify-content: space-between; border-top: 1px solid rgba(128,128,128,0.25); padding-top: 10px; margin-top: 8px; }
.nq-stat-box b { font-size: 17px; color: var(--tomato-color, #f0f6fc); }
.nq-stat-box span { font-size: 11px; color: #8b949e; }
.nq-target-link { font-weight: 600; color: var(--tomato-color, #f0f6fc); cursor: pointer; border-bottom: 1px dashed #00d0b6; display: inline-block; padding-bottom: 2px; }
.nq-target-link:hover { color: #00d0b6; }
</style>
<script type="text/javascript">
//<% nvram("http_id,nq_ping_target,nq_dns_target"); %>
</script>
<script type="text/javascript" src="nq_fix.js"></script>
</head>
<body onload="init()">
<form id="t_fom" method="post" action="tomato.cgi">
<table id="container" cellspacing="0">
<tr><td colspan="2" id="header">
  <div class="title"><a href="javascript:location.reload()" title="Refresh current page">Tomato64</a></div>
  <div class="version">Version <% version(); %> on <% nv("t_model_name"); %><span class="blinking bl2"><script><% anonupdate(); %> anon_update()</script>&nbsp;</span></div>
</td></tr>
<tr id="body"><td id="navi"><script type="text/javascript">navi()</script></td>
<td id="content">
<div id="ident"><% ident(); %></div>

<div class="nq-card" style="margin-bottom:16px; flex-direction:row; align-items:center; flex-wrap:wrap; gap:16px;">
  <div>
    <div class="nq-sub">Network Quality Score</div>
    <div><span id="nq-score" class="nq-big">--</span><span id="nq-label" class="nq-badge">Measuring...</span></div>
  </div>
  <div style="display:flex; gap:32px;">
    <div>
      <div class="nq-sub">Internet Reachability Target</div>
      <div id="nq-target-ping" class="nq-target-link" onclick="openTargetModal()" title="Click to change target">1.1.1.1</div>
    </div>
    <div>
      <div class="nq-sub">DNS Resolution Target</div>
      <div id="nq-target-dns" class="nq-target-link" onclick="openTargetModal()" title="Click to change target">google.com</div>
    </div>
  </div>
</div>

<div class="nq-grid-3">
  <div class="nq-card">
    <div>
      <div id="nq-resp" class="nq-big">--</div>
      <div class="nq-sub">Response Score</div>
      <div style="margin-top:12px;">
        <div class="nq-row"><span>WAN Gateway</span><span id="nq-gw" class="nq-val">-- ms</span></div>
        <div id="nq-seg-gw" class="nq-seg"></div>
        <div class="nq-row"><span>Internet Latency</span><span id="nq-inet" class="nq-val">-- ms</span></div>
        <div id="nq-seg-inet" class="nq-seg"></div>
        <div class="nq-row"><span>DNS Lookup</span><span id="nq-dns" class="nq-val">-- ms</span></div>
        <div id="nq-seg-dns" class="nq-seg"></div>
      </div>
    </div>
    <div class="nq-stats3">
      <div class="nq-stat-box"><div class="nq-sub">Typical</div><b id="nq-typ">--</b> <span>ms</span></div>
      <div class="nq-stat-box"><div class="nq-sub">Worst</div><b id="nq-wst">--</b> <span>ms</span></div>
      <div class="nq-stat-box"><div class="nq-sub">Jitter</div><b id="nq-jit">--</b> <span>ms</span></div>
    </div>
  </div>

  <div class="nq-card">
    <div>
      <div id="nq-rel" class="nq-big">--</div>
      <div class="nq-sub">Reliable Score</div>
      <div style="margin-top:18px;">
        <div class="nq-row"><span>Status</span><span id="nq-status" class="nq-val">Checking...</span></div>
        <div id="nq-seg-status" class="nq-seg-lg"></div>
      </div>
      <div style="margin-top:18px;">
        <div class="nq-row"><span>Packet Loss</span><span id="nq-loss" class="nq-val">0% Loss</span></div>
        <div id="nq-seg-loss" class="nq-seg-lg"></div>
      </div>
    </div>
    <div style="display:flex; justify-content:space-between; font-size:11px; color:#8b949e; margin-top:18px;">
      <span>History (30 samples)</span>
      <span>Now</span>
    </div>
  </div>

  <div class="nq-card">
    <div>
      <div id="nq-rate-tot" class="nq-big">0.00</div>
      <div class="nq-sub">Rate Total (KB/s)</div>
      <div class="nq-row" style="margin-top:18px;"><span>Download</span><span id="nq-dl" class="nq-val">0.00 KB/s</span></div>
      <div class="nq-row" style="margin-top:18px;"><span>Upload</span><span id="nq-ul" class="nq-val" style="color:#38bdf8;">0.00 KB/s</span></div>
    </div>
    <canvas id="rate-chart" style="width:100%; height:68px; margin-top:14px; background:var(--tomato-background, #0d1117); border:1px solid rgba(128,128,128,0.25); border-radius:8px; display:block;"></canvas>
  </div>
</div>

<div class="nq-card">
  <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px;">
    <span style="font-weight:700; font-size:15px; color:var(--tomato-color, #f0f6fc);">Speedtest <span style="background:#f59e0b; color:#090c10; font-size:10px; padding:2px 6px; border-radius:4px; margin-left:6px; font-weight:800;">LIVE</span></span>
    <span style="font-size:11px; color:#8b949e;">Powered by Cloudflare Edge</span>
  </div>
  <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px; margin-bottom:16px;">
    <div class="nq-inner">
      <div class="nq-sub">DOWNLOAD</div>
      <div id="st-dl" style="font-size:38px; font-weight:800; color:var(--tomato-color, #f0f6fc); margin:6px 0;">0</div>
      <div style="font-size:12px; color:#8b949e;">Mbps</div>
    </div>
    <div class="nq-inner">
      <div class="nq-sub">UPLOAD</div>
      <div id="st-ul" style="font-size:38px; font-weight:800; color:var(--tomato-color, #f0f6fc); margin:6px 0;">0</div>
      <div style="font-size:12px; color:#8b949e;">Mbps</div>
    </div>
  </div>
  <div style="display:flex; justify-content:space-between; align-items:center;">
    <div style="font-size:12px; color:#8b949e;">Ping: <b id="st-ping" style="color:var(--tomato-color, #f0f6fc);">-- ms</b> &nbsp;&bull;&nbsp; <span id="st-state">Ready</span></div>
    <button type="button" id="st-btn" onclick="runSpeedtest()">&#9654; Run Speedtest</button>
  </div>
</div>

</td></tr>
<tr><td id="footer" colspan="2">&nbsp;</td></tr>
</table>
</form>

<div id="nq-modal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.75); z-index:9999; align-items:center; justify-content:center;">
  <div style="background:var(--tomato-panel-background, #161b22); border:1px solid rgba(128,128,128,0.35); border-radius:12px; padding:22px 24px; width:360px; max-width:90%; box-shadow:0 12px 32px rgba(0,0,0,0.65); color:var(--tomato-color, #f0f6fc);">
    <div style="font-size:16px; font-weight:700; margin-bottom:16px;">Edit Monitoring Targets</div>
    <div style="margin-bottom:14px;">
      <label style="display:block; font-size:11px; color:#8b949e; text-transform:uppercase; margin-bottom:6px;">Internet Reachability Target (IP / Host)</label>
      <input type="text" id="inp-ping-target" value="1.1.1.1" style="width:100%; box-sizing:border-box; padding:8px 10px; border-radius:6px;">
    </div>
    <div style="margin-bottom:20px;">
      <label style="display:block; font-size:11px; color:#8b949e; text-transform:uppercase; margin-bottom:6px;">DNS Resolution Target (Domain)</label>
      <input type="text" id="inp-dns-target" value="google.com" style="width:100%; box-sizing:border-box; padding:8px 10px; border-radius:6px;">
    </div>
    <div style="display:flex; justify-content:flex-end; gap:10px;">
      <button type="button" onclick="closeTargetModal()" style="background:#21262d !important; color:#e6edf3 !important; border:1px solid #30363d !important;">Cancel</button>
      <button type="button" onclick="saveTargets()">Save &amp; Apply</button>
    </div>
  </div>
</div>

</body>
</html>
HTML
cat << 'JS' > /www/nq_fix.js
var lastRx = 0, lastTx = 0, lastTime = 0;

function loadHist(key, len, defVal) {
  try {
    var saved = JSON.parse(localStorage.getItem(key));
    if (Array.isArray(saved) && saved.length === len) return saved;
  } catch (e) {}
  return new Array(len).fill(defVal);
}

var histDl  = loadHist('nq_hist_dl', 24, 0);
var histUl  = loadHist('nq_hist_ul', 24, 0);
var segGw   = loadHist('nq_seg_gw', 30, null);
var segInet = loadHist('nq_seg_inet', 30, null);
var segDns  = loadHist('nq_seg_dns', 30, null);
var segSt   = loadHist('nq_seg_st', 30, null);
var segLs   = loadHist('nq_seg_ls', 30, null);

function saveAllHist() {
  try {
    localStorage.setItem('nq_hist_dl', JSON.stringify(histDl));
    localStorage.setItem('nq_hist_ul', JSON.stringify(histUl));
    localStorage.setItem('nq_seg_gw', JSON.stringify(segGw));
    localStorage.setItem('nq_seg_inet', JSON.stringify(segInet));
    localStorage.setItem('nq_seg_dns', JSON.stringify(segDns));
    localStorage.setItem('nq_seg_st', JSON.stringify(segSt));
    localStorage.setItem('nq_seg_ls', JSON.stringify(segLs));
  } catch (e) {}
}

function drawSegs(id, arr) {
  var el = E(id); if (!el) return;
  var h = '';
  for (var i = 0; i < 30; i++) {
    var item = arr.at(i);
    var c = 'rgba(138,148,158,0.28)';
    var tip = 'No sample yet';
    if (item && typeof item === 'object') {
      c = item.s === 2 ? '#f59e0b' : '#00d0b6';
      tip = item.t + ' - ' + item.v;
    }
    h += '<div title="' + tip + '" style="background:' + c + ';border-radius:2px;height:100%;cursor:help;"></div>';
  }
  el.innerHTML = h;
}

function drawRate() {
  var c = E('rate-chart'); if (!c || !c.getContext) return;
  var w = c.width = c.offsetWidth || 280, h = c.height = 68;
  var ctx = c.getContext('2d'); ctx.clearRect(0, 0, w, h);
  var m = Math.max.apply(null, histDl.concat(histUl)); if (m < 10) m = 10;
  function line(a, col, fill) {
    ctx.beginPath();
    for (var i = 0; i < a.length; i++) {
      var x = i * (w / (a.length - 1)), y = h - 6 - ((a.at(i) / m) * (h - 14));
      if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
    }
    ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.stroke();
    if (fill) { ctx.lineTo(w, h); ctx.lineTo(0, h); ctx.closePath(); ctx.fillStyle = fill; ctx.fill(); }
  }
  line(histDl, '#00d0b6', 'rgba(0,208,182,0.15)');
  line(histUl, '#38bdf8', 'rgba(56,189,248,0.10)');
}

function openTargetModal() {
  var p = (window.NQ_DATA && window.NQ_DATA.ping_target) || nvram.nq_ping_target || '1.1.1.1';
  var d = (window.NQ_DATA && window.NQ_DATA.dns_target) || nvram.nq_dns_target || 'google.com';
  E('inp-ping-target').value = p;
  E('inp-dns-target').value = d;
  E('nq-modal').style.display = 'flex';
}

function closeTargetModal() { E('nq-modal').style.display = 'none'; }

function saveTargets() {
  var p = E('inp-ping-target').value.trim() || '1.1.1.1';
  var d = E('inp-dns-target').value.trim() || 'google.com';
  E('nq-target-ping').innerHTML = p;
  E('nq-target-dns').innerHTML = d;
  closeTargetModal();
  var xhr = new XMLHttpRequest();
  xhr.open('POST', 'tomato.cgi', true);
  xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
  xhr.send('nq_ping_target=' + encodeURIComponent(p) + '&nq_dns_target=' + encodeURIComponent(d) + '&_service=&_http_id=' + escapeCGI(nvram.http_id));
}

function renderNQ(d) {
  if (!d) return;
  var now = Date.now();
  var ts = new Date().toTimeString().slice(0, 8);
  if (d.ping_target && E('nq-target-ping')) E('nq-target-ping').innerHTML = d.ping_target;
  if (d.dns_target && E('nq-target-dns')) E('nq-target-dns').innerHTML = d.dns_target;

  E('nq-score').innerHTML = d.score;
  E('nq-label').innerHTML = d.score >= 90 ? 'Rock Solid' : (d.score >= 70 ? 'Good' : 'Poor');
  E('nq-label').style.color = d.score >= 70 ? '#00d0b6' : '#f59e0b';
  E('nq-resp').innerHTML = d.resp_score;
  E('nq-gw').innerHTML = d.gw_ms + ' ms';
  E('nq-inet').innerHTML = d.inet_ms + ' ms';
  E('nq-dns').innerHTML = d.dns_ms + ' ms';
  E('nq-typ').innerHTML = d.typical;
  E('nq-wst').innerHTML = d.worst;
  E('nq-jit').innerHTML = d.jitter;
  E('nq-rel').innerHTML = d.rel_score;
  E('nq-status').innerHTML = d.loss < 20 ? 'Responsive' : 'Unstable';
  E('nq-loss').innerHTML = d.loss + '% Loss';

  segGw.push({ s: d.gw_ms > 15 ? 2 : 1, t: ts, v: d.gw_ms + ' ms' }); segGw.shift();
  segInet.push({ s: (d.inet_ms > 35 || d.jitter > 15) ? 2 : 1, t: ts, v: d.inet_ms + ' ms (Jitter ' + d.jitter + ' ms)' }); segInet.shift();
  segDns.push({ s: d.dns_ms > 30 ? 2 : 1, t: ts, v: d.dns_ms + ' ms' }); segDns.shift();
  segSt.push({ s: (d.loss >= 20 || d.inet_ms > 60) ? 2 : 1, t: ts, v: d.loss < 20 ? 'Responsive' : 'Unstable' }); segSt.shift();
  segLs.push({ s: d.loss > 0 ? 2 : 1, t: ts, v: d.loss + '% Loss' }); segLs.shift();

  drawSegs('nq-seg-gw', segGw); drawSegs('nq-seg-inet', segInet); drawSegs('nq-seg-dns', segDns);
  drawSegs('nq-seg-status', segSt); drawSegs('nq-seg-loss', segLs);

  if (lastTime > 0 && d.rx >= lastRx) {
    var dt = (now - lastTime) / 1000;
    if (dt > 0) {
      var dl = parseFloat(((d.rx - lastRx) / 1024 / dt).toFixed(2));
      var ul = parseFloat(((d.tx - lastTx) / 1024 / dt).toFixed(2));
      E('nq-rate-tot').innerHTML = (dl + ul).toFixed(2);
      E('nq-dl').innerHTML = dl.toFixed(2) + ' KB/s';
      E('nq-ul').innerHTML = ul.toFixed(2) + ' KB/s';
      histDl.push(dl); histDl.shift(); histUl.push(ul); histUl.shift();
    }
  }
  lastRx = d.rx; lastTx = d.tx; lastTime = now;
  saveAllHist();
  drawRate();
}

function updateNQ() {
  var old = E('dyn-js'); if (old) old.remove();
  var s = document.createElement('script'); s.id = 'dyn-js';
  s.src = 'nq_data.js?_=' + Date.now();
  s.onload = function() { renderNQ(window.NQ_DATA); };
  document.head.appendChild(s);
  setTimeout(updateNQ, 3000);
}

function runUploadMulti(host, btn) {
  E('st-state').innerHTML = 'Testing Upload (8 threads, 4s)...';
  var threads = 8, chunkSize = 12000000;
  var active = true, warmBytes = 0, warmTime = 0, totalSent = 0;
  var tStart = performance.now(), lastUi = 0;
  setTimeout(function() { active = false; }, 4000);

  function spawn(idx) {
    if (!active) return;
    var data = new Uint8Array(chunkSize);
    var xhr = new XMLHttpRequest();
    var prevLoaded = 0;
    xhr.open('POST', host + '/__up?r=' + idx + '_' + Date.now(), true);
    xhr.upload.onprogress = function(e) {
      if (e.lengthComputable && active) {
        var delta = e.loaded - prevLoaded;
        prevLoaded = e.loaded;
        totalSent += delta;
        var now = performance.now();
        if (warmTime === 0 && (now - tStart) >= 350) { warmTime = now; warmBytes = totalSent; }
        if (warmTime > 0 && (now - lastUi) > 120) {
          var sec = (now - warmTime) / 1000;
          if (sec > 0.1) E('st-ul').innerHTML = (((totalSent - warmBytes) * 8) / sec / 1000000).toFixed(1);
          lastUi = now;
        }
      }
    };
    xhr.onload = function() { if (active) spawn(idx); };
    xhr.onerror = function() { if (active) spawn(idx); };
    xhr.send(data);
  }
  for (var t = 0; t < threads; t++) spawn(t);
  setTimeout(function() {
    var now = performance.now();
    if (warmTime > 0) {
      var sec = (now - warmTime) / 1000;
      E('st-ul').innerHTML = (((totalSent - warmBytes) * 8) / sec / 1000000).toFixed(1);
    }
    E('st-state').innerHTML = 'Completed';
    btn.disabled = false;
  }, 4200);
}

function runSpeedtest() {
  var btn = E('st-btn'); btn.disabled = true;
  E('st-dl').innerHTML = '0.0'; E('st-ul').innerHTML = '0.0';
  E('st-state').innerHTML = 'Testing Ping...';
  var host = 'https://speed.' + 'cloudflare.com';
  var t0 = performance.now();
  fetch(host + '/__down?bytes=0', {cache: 'no-store'}).then(function() {
    t0 = performance.now();
    return fetch(host + '/__down?bytes=0', {cache: 'no-store'});
  }).then(function() {
    E('st-ping').innerHTML = Math.round(performance.now() - t0) + ' ms';
    E('st-state').innerHTML = 'Testing Download (6 threads)...';
    var threads = 6, loadedArr = new Array(threads).fill(0);
    var td = performance.now(), lu = 0;
    var tasks = new Array(threads).fill(0).map(function(val, idx) {
      return fetch(host + '/__down?bytes=35000000&r=' + idx + '_' + Date.now(), {cache: 'no-store'}).then(function(res) {
        var rd = res.body.getReader();
        function pump() {
          return rd.read().then(function(ch) {
            if (ch.done) return;
            loadedArr.splice(idx, 1, loadedArr.at(idx) + ch.value.byteLength);
            var now = performance.now();
            if (now - lu > 120) {
              var tot = loadedArr.reduce(function(a, b) { return a + b; }, 0);
              var sec = (now - td) / 1000;
              if (sec > 0.05) E('st-dl').innerHTML = ((tot * 8) / sec / 1000000).toFixed(1);
              lu = now;
            }
            return pump();
          });
        }
        return pump();
      });
    });
    return Promise.all(tasks).then(function() {
      var tot = loadedArr.reduce(function(a, b) { return a + b; }, 0);
      var sec = (performance.now() - td) / 1000;
      E('st-dl').innerHTML = ((tot * 8) / sec / 1000000).toFixed(1);
      runUploadMulti(host, btn);
    });
  }).catch(function() { E('st-state').innerHTML = 'Error'; btn.disabled = false; });
}

function init() {
  if (nvram.nq_ping_target && E('nq-target-ping')) E('nq-target-ping').innerHTML = nvram.nq_ping_target;
  if (nvram.nq_dns_target && E('nq-target-dns')) E('nq-target-dns').innerHTML = nvram.nq_dns_target;
  drawSegs('nq-seg-gw', segGw); drawSegs('nq-seg-inet', segInet); drawSegs('nq-seg-dns', segDns);
  drawSegs('nq-seg-status', segSt); drawSegs('nq-seg-loss', segLs);
  drawRate(); updateNQ();
}
JS
grep -q "netquality.asp" /www/tomato.js || sed -i "s/\['Overview',[[:space:]]*'overview.asp'\],/\['Overview', 'overview.asp'\],\n\['Network Quality', 'netquality.asp'\],/" /www/tomato.js
cp -f /www/status-netquality.asp /www/nq_fix.js /tmp/mnt/sda1/custom-themes/
[ -d /opt/www ] && cp -f /www/status-netquality.asp /www/nq_fix.js /www/tomato.js /opt/www/
echo "Network Quality UI v1.1 installed!"
