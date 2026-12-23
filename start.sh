#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "PORT must be between 1 and 65535." >&2; exit 1; }

run_timed() { /usr/bin/time -p "$@"; }
source_dir="$PROJECT_DIR/src"
build_dir="$PROJECT_DIR/dist"
source_file="$source_dir/index.html"
built_file="$build_dir/index.html"
run_timed mkdir -p "$source_dir" "$build_dir"

# This dependency-free starter is also the recoverable source for an empty project.
if [[ ! -f "$source_file" ]]; then
  /usr/bin/time -p cat > "$source_file" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#f6f3ed">
<title>Handy — Rock Paper Scissors</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Mono:wght@400;500&family=DM+Sans:wght@400;500;600;700;800&display=swap');
:root{color-scheme:light;--ink:#252722;--muted:#85877f;--paper:#f6f3ed;--card:#fffefa;--line:#e9e6de;--green:#c7f36b;--coral:#ff806d;--blue:#8daaf7;--shadow:0 20px 60px #46453712}*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font-family:'DM Sans',system-ui,sans-serif;min-height:100vh}.wrap{max-width:1060px;margin:auto;padding:28px 30px 44px}.top{display:flex;align-items:center;justify-content:space-between}.brand{display:flex;align-items:center;gap:10px;font-weight:800;font-size:19px;letter-spacing:-.7px}.brandmark{display:grid;place-items:center;width:34px;height:34px;border-radius:12px;background:var(--ink);color:var(--green);font-size:18px}.roundtag,.mono{font:500 11px 'DM Mono',monospace;letter-spacing:1.2px;text-transform:uppercase;color:var(--muted)}.roundtag{background:#eae7df;border-radius:99px;padding:9px 13px}.intro{text-align:center;padding:47px 0 25px}.eyebrow{font:500 11px 'DM Mono',monospace;color:#83867b;letter-spacing:2px;text-transform:uppercase}.intro h1{font-size:clamp(34px,6vw,57px);line-height:1.02;letter-spacing:-3px;margin:12px 0 10px}.intro p{font-size:15px;color:var(--muted);margin:0}.arena{display:grid;grid-template-columns:1fr minmax(200px,.8fr) 1fr;gap:16px;align-items:stretch}.player,.center{background:var(--card);border:1px solid var(--line);border-radius:24px;box-shadow:var(--shadow)}.player{padding:21px 22px 18px;min-height:230px;display:flex;flex-direction:column;align-items:center}.playerhead{width:100%;display:flex;align-items:center;justify-content:space-between}.name{font-weight:700;font-size:14px}.online{display:flex;align-items:center;gap:6px;color:#7e8178;font-size:11px}.dot{width:7px;height:7px;background:#a2d85b;border-radius:50%}.avatar{height:83px;width:83px;margin:17px auto 9px;border-radius:28px;display:grid;place-items:center;font-size:43px;position:relative;overflow:hidden}.you .avatar{background:#edf5dc}.cpu .avatar{background:#fce8e1}.avatar:after{content:'';position:absolute;width:44px;height:14px;background:#ffffff68;border-radius:50%;top:14px;left:-9px;transform:rotate(-40deg)}.score{font:500 12px 'DM Mono',monospace;color:var(--muted)}.score strong{font-size:17px;color:var(--ink);margin-left:5px}.move{height:36px;margin-top:8px;font-size:12px;color:#74776e}.move b{font-size:19px;vertical-align:-2px;margin-right:5px}.center{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:20px;text-align:center;background:#f0eee7;box-shadow:none}.versus{font:500 11px 'DM Mono',monospace;letter-spacing:3px;color:#a1a198}.result{font-size:23px;font-weight:800;letter-spacing:-.8px;margin:12px 0 5px;min-height:30px}.hint{font-size:12px;color:var(--muted);line-height:1.5;min-height:36px}.best{margin-top:12px;padding:8px 11px;background:#e6e3da;border-radius:10px;font:10px 'DM Mono',monospace;color:#74766e}.choices{display:flex;justify-content:center;gap:12px;margin:23px 0 12px}.choice{width:88px;height:82px;border:1px solid var(--line);border-radius:20px;background:var(--card);font-size:31px;cursor:pointer;transition:transform .16s,background .16s,border-color .16s;box-shadow:0 4px 10px #4645370a}.choice:hover{transform:translateY(-4px);border-color:#b9d778;background:#fbfff2}.choice:active{transform:scale(.94)}.choice:focus-visible,button:focus-visible{outline:3px solid #90abfa;outline-offset:3px}.choice span{display:block;font:10px 'DM Mono',monospace;color:#77796f;margin-top:4px;text-transform:uppercase;letter-spacing:.7px}.foot{display:flex;align-items:center;justify-content:space-between;margin-top:20px}.status{font-size:12px;color:var(--muted)}.reset{border:0;background:transparent;color:#72756c;font:500 11px 'DM Mono',monospace;text-transform:uppercase;letter-spacing:.8px;cursor:pointer;padding:9px}.reset:hover{color:var(--ink)}.history{display:flex;gap:6px;margin-top:16px;min-height:24px;justify-content:center}.pip{width:23px;height:6px;border-radius:5px;background:#dedbd2}.pip.win{background:#a9d657}.pip.loss{background:#f28b78}.pip.draw{background:#b3b0a7}.rule{margin:30px auto 0;border-top:1px solid var(--line);padding-top:17px;text-align:center;color:#98998f;font-size:11px}.flash{animation:pop .28s ease}@keyframes pop{50%{transform:scale(1.09)}}@media(max-width:680px){.wrap{padding:19px 16px 30px}.intro{padding:40px 0 20px}.intro h1{letter-spacing:-2px}.arena{grid-template-columns:1fr 1fr;gap:10px}.player{min-height:205px;padding:16px 12px}.center{grid-column:1/-1;grid-row:2;min-height:112px}.you{grid-column:1;grid-row:1}.cpu{grid-column:2;grid-row:1}.avatar{height:71px;width:71px;font-size:37px;margin:15px auto 8px}.result{margin:4px 0 2px}.best{margin-top:6px}.choices{gap:9px;margin:21px 0 9px}.choice{width:calc((100vw - 56px)/3);max-width:100px;height:76px;border-radius:17px}.foot{margin-top:16px}.rule{margin-top:24px}}
</style>
</head>
<body><main class="wrap">
<header class="top"><div class="brand"><span class="brandmark">✳</span> handy.</div><span class="roundtag" id="round">ROUND 01 / 05</span></header>
<section class="intro"><div class="eyebrow">A tiny game of chance</div><h1>Read the hands.<br>Beat the odds.</h1><p>First to three wins takes the match. Make your move.</p></section>
<section class="arena" aria-label="Match score">
<article class="player you"><div class="playerhead"><span class="name">You</span><span class="online"><i class="dot"></i> PLAYER</span></div><div class="avatar" aria-hidden="true">🧑🏻‍🎨</div><div class="score">SCORE <strong id="youScore">0</strong></div><div class="move" id="youMove">Pick a hand below</div></article>
<div class="center"><div class="versus">YOU&nbsp; VS&nbsp; COMPUTER</div><div class="result" id="result" aria-live="polite">Ready?</div><div class="hint" id="hint">Choose rock, paper, or scissors<br>to start the match.</div><div class="best">BEST OF 5&nbsp; · &nbsp;FIRST TO 3</div></div>
<article class="player cpu"><div class="playerhead"><span class="name">Computer</span><span class="online"><i class="dot" style="background:#ffad98"></i> READY</span></div><div class="avatar" aria-hidden="true">🤖</div><div class="score">SCORE <strong id="cpuScore">0</strong></div><div class="move" id="cpuMove">Waiting for you</div></article>
</section>
<div class="choices" aria-label="Choose your move"><button class="choice" data-move="rock" aria-label="Choose rock">✊<span>Rock</span></button><button class="choice" data-move="paper" aria-label="Choose paper">✋<span>Paper</span></button><button class="choice" data-move="scissors" aria-label="Choose scissors">✌️<span>Scissors</span></button></div>
<footer class="foot"><div class="status" id="status">Best of five · First to 3 wins</div><button class="reset" id="reset">↻ &nbsp;New match</button></footer><div class="history" id="history" aria-label="Round history"></div>
<div class="rule">Rock beats scissors · Paper beats rock · Scissors beat paper</div></main>
<script>
(()=>{const icons={rock:'✊',paper:'✋',scissors:'✌️'}, beats={rock:'scissors',paper:'rock',scissors:'paper'};let you=0,cpu=0,rounds=[];const $=id=>document.getElementById(id);function render(){ $('youScore').textContent=you;$('cpuScore').textContent=cpu;$('round').textContent=`ROUND ${String(rounds.length+1).padStart(2,'0')} / 05`;$('history').innerHTML=rounds.map(r=>`<i class="pip ${r}" title="${r}"></i>`).join('');}function play(move){if(you===3||cpu===3)return;const hand=['rock','paper','scissors'][Math.floor(Math.random()*3)];$('youMove').innerHTML=`<b>${icons[move]}</b> ${move}`;$('cpuMove').innerHTML=`<b>${icons[hand]}</b> ${hand}`;let verdict;if(move===hand){verdict='draw';$('result').textContent='A tie!';$('hint').textContent='Same hand. Try your luck again.'}else if(beats[move]===hand){verdict='win';you++;$('result').textContent='You win!';$('hint').textContent=`${move} beats ${hand}. Nice read.`}else{verdict='loss';cpu++;$('result').textContent='Not this time';$('hint').textContent=`${hand} beats ${move}. Get the next one.`}rounds.push(verdict);$('status').textContent=you===3?'🏆 Match won! You beat the odds.':cpu===3?'Computer wins this match. Run it back?':`Round ${rounds.length} complete · First to 3 wins`;document.querySelector('.center').classList.remove('flash');void document.querySelector('.center').offsetWidth;document.querySelector('.center').classList.add('flash');render();if(you===3||cpu===3){document.querySelectorAll('.choice').forEach(b=>b.disabled=true);$('hint').textContent='Hit New match whenever you’re ready.'}}function reset(){you=0;cpu=0;rounds=[];$('result').textContent='Ready?';$('hint').innerHTML='Choose rock, paper, or scissors<br>to start the match.';$('youMove').textContent='Pick a hand below';$('cpuMove').textContent='Waiting for you';$('status').textContent='Best of five · First to 3 wins';document.querySelectorAll('.choice').forEach(b=>b.disabled=false);render()}document.querySelectorAll('.choice').forEach(b=>b.addEventListener('click',()=>play(b.dataset.move)));$('reset').addEventListener('click',reset);document.addEventListener('keydown',e=>{const key={r:'rock',p:'paper',s:'scissors'}[e.key.toLowerCase()];if(key)play(key)});render()})();
</script></body></html>
HTML
fi

if [[ ! -f "$built_file" || "$source_file" -nt "$built_file" ]]; then
  run_timed cp "$source_file" "$built_file"
fi
run_timed test -s "$built_file"
deployment_file="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}/deployment-output.json"
run_timed mkdir -p "$(dirname "$deployment_file")"
run_timed node -e 'const fs=require("node:fs");fs.writeFileSync(process.argv[1],JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' "$deployment_file" "$PROJECT_DIR" "$build_dir"
echo "Serving $build_dir on port $PORT"
run_timed python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$build_dir"
