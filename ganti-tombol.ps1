if (-not (Test-Path "_quarto.yml")) { Write-Host "Jalankan di folder proyek Quarto." -ForegroundColor Red; return }

$baru = @"
<style>
.btt-box { display:flex; flex-direction:column; align-items:center; gap:8px; margin-top:18px; }
.btt-robot { width:90px; height:auto; }
.btt-btn { background:#7f0000; color:#fff; border:0; cursor:pointer; width:170px;
  padding:7px 14px; border-radius:999px; font-weight:600; font-size:.85rem;
  box-shadow:0 4px 10px rgba(110,16,16,.3); }
.btt-btn:hover { background:#a00000; }
.btt-speed { width:170px; font-size:.75rem; text-align:center; color:#5a0a0a; }
.btt-speed input { width:100%; accent-color:#7f0000; }
.btt-badge { background:rgba(127,0,0,.1); color:#5a0a0a; font-size:.72rem; padding:4px 12px; border-radius:999px; }
.btt-float { position:fixed; right:12px; bottom:12px; z-index:9999; background:#fff;
  padding:10px; border-radius:14px; box-shadow:0 4px 16px rgba(0,0,0,.2); }
.btt-float .btt-robot, .btt-float .btt-badge { display:none; }
</style>
<script>
window.addEventListener("load", function () {
  var meta = document.querySelector('meta[name="quarto:offset"]');
  var root = meta ? meta.content : "./";
  var box = document.createElement("div");
  box.className = "btt-box";
  box.innerHTML = '<img class="btt-robot" src="' + root + 'images/robot.png" alt="">' +
    '<button type="button" class="btt-btn btt-up">Ke Atas &#8593;</button>' +
    '<button type="button" class="btt-btn btt-down">Ke Bawah &#8595;</button>' +
    '<button type="button" class="btt-btn btt-auto">&#9654; Scroll Otomatis</button>' +
    '<label class="btt-speed">Kecepatan: <b>60</b> px/detik' +
    '<input type="range" min="20" max="400" step="10" value="60"></label>' +
    '<span class="btt-badge">SDT-11012 &bull; Modul P09</span>';

  var auto = box.querySelector(".btt-auto");
  var slider = box.querySelector("input");
  var label = box.querySelector(".btt-speed b");
  var frame = null, last = 0, pos = 0;

  function maxScroll() { return document.documentElement.scrollHeight - window.innerHeight; }

  function stop() {
    if (frame !== null) cancelAnimationFrame(frame);
    frame = null;
    auto.innerHTML = "&#9654; Scroll Otomatis";
  }

  function step(now) {
    if (last) pos += Number(slider.value) * (now - last) / 1000;
    last = now;
    window.scrollTo({ top: pos, behavior: "instant" });
    if (pos >= maxScroll()) { stop(); return; }
    frame = requestAnimationFrame(step);
  }

  auto.addEventListener("click", function () {
    if (frame !== null) { stop(); return; }
    last = 0; pos = window.scrollY;
    auto.innerHTML = "&#10074;&#10074; Jeda";
    frame = requestAnimationFrame(step);
  });

  slider.addEventListener("input", function () { label.textContent = slider.value; });

  box.querySelector(".btt-up").addEventListener("click", function () {
    stop(); window.scrollTo({ top: 0, behavior: "smooth" });
  });
  box.querySelector(".btt-down").addEventListener("click", function () {
    stop(); window.scrollTo({ top: maxScroll(), behavior: "smooth" });
  });

  // berhenti kalau pembaca menggulir sendiri
  ["wheel", "touchstart", "keydown", "mousedown"].forEach(function (ev) {
    window.addEventListener(ev, function (e) {
      if (!box.contains(e.target)) stop();
    }, { passive: true });
  });

  var actions = document.querySelector(".toc-actions");
  if (actions && actions.offsetParent) { actions.insertAdjacentElement("afterend", box); }
  else { box.classList.add("btt-float"); document.body.appendChild(box); }
});
</script>
"@

$pola = '(?s)<style>(?:(?!</style>).)*?\.btt-box(?:(?!</style>).)*?</style>\s*<script>.*?</script>'
$jumlah = 0

Get-ChildItem -Recurse -File -Include *.qmd, *.html |
    Where-Object { $_.FullName -notmatch '\\(_site|\.quarto|_freeze|docs|site_libs)\\' } |
    ForEach-Object {
        $isi = [IO.File]::ReadAllText($_.FullName)
        if ([regex]::IsMatch($isi, $pola)) {
            Copy-Item -LiteralPath $_.FullName -Destination "$($_.FullName).bak" -Force
            $hasil = [regex]::Replace($isi, $pola, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $baru })
            [IO.File]::WriteAllText($_.FullName, $hasil)
            Write-Host "Diganti: $($_.Name)"
            $jumlah++
        }
    }

Write-Host "Total file diganti: $jumlah"
if (-not (Test-Path "images\robot.png")) { Write-Host "Peringatan: images\robot.png belum ada." -ForegroundColor Yellow }
if ($jumlah -gt 0) { quarto render }
