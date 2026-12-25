import { config } from './config.js';
import type { Lang } from './content/index.js';

const shell = (lang: Lang, title: string, body: string, extra = '') => `<!doctype html>
<html lang="${lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${title} · Totally Not Guilty</title>
<style>
:root{--ink:#17132b;--paper:#fff4dc;--mustard:#ffc53d;--tomato:#ff4d3a;--mint:#2fcfa0;--blue:#3d6bff}
*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font:17px/1.6 system-ui,sans-serif}
main{max-width:720px;margin:0 auto;padding:32px 20px 80px}
h1{font-size:clamp(28px,7vw,44px);line-height:1.05;margin:0 0 20px;font-weight:900;letter-spacing:-.02em}
h2{font-size:21px;margin:32px 0 6px}a{color:var(--blue)}p{margin:8px 0}
button,input{font:inherit}input{display:block;width:100%;padding:14px;margin:8px 0;border:3px solid var(--ink);border-radius:14px;background:#fff}
button{border:3px solid var(--ink);border-radius:16px;background:var(--mustard);color:var(--ink);font-weight:800;padding:14px 20px;box-shadow:0 5px 0 var(--ink);cursor:pointer}
button:active{transform:translateY(4px);box-shadow:0 1px 0 var(--ink)}button:focus-visible,input:focus-visible{outline:4px solid var(--blue);outline-offset:2px}
${extra}</style></head><body><main>${body}</main></body></html>`;

export function votePage(code: string, lang: Lang): string {
  const fr = lang === 'fr';
  const s = {
    title: fr ? 'Qui est coupable ?' : 'Who’s guilty?',
    wait: fr ? 'Le vote n’est pas ouvert. Reste là, ça va crier.' : 'Voting isn’t open yet. Stay here, there will be screaming.',
    ok: fr ? 'Vote enregistré. Tu peux changer d’avis, comme un vrai suspect.' : 'Vote counted. You can change your mind, like a real suspect.',
    pick: fr ? 'Appuie sur le suspect que tu trouves louche.' : 'Tap the suspect you don’t trust.',
    gone: fr ? 'Ce salon n’existe plus.' : 'This room is gone.',
    off: fr ? 'Connexion perdue, on réessaie…' : 'Connection lost, retrying…',
  };
  return shell(lang, s.title, `
<p style="font-weight:800">TOTALLY NOT GUILTY · ${code}</p><h1>${s.title}</h1><p id="msg" role="status">${s.wait}</p><div id="opts"></div>
<script>
const S=${JSON.stringify(s)},code=${JSON.stringify(code)};
let voter=localStorage.getItem('tng_voter');if(!voter){voter=crypto.randomUUID();localStorage.setItem('tng_voter',voter)}
let mine={},room=null;const opts=document.getElementById('opts'),msg=document.getElementById('msg');
function draw(){const k=room.round;opts.replaceChildren(...room.options.map((o,i)=>{const b=document.createElement('button');b.className='opt o'+i;b.disabled=!room.open;b.setAttribute('aria-pressed',mine[k]===o.id);
const n=document.createElement('span');n.textContent=o.name;const p=document.createElement('b');p.textContent=(room.total?Math.round(100*o.n/room.total):0)+' %';b.style.setProperty('--w',(room.total?100*o.n/room.total:0)+'%');b.append(n,p);b.onclick=()=>send(o.id);return b}));
msg.textContent=!room.open?S.wait:mine[k]?S.ok:S.pick}
async function send(c){try{const r=await fetch('/api/rooms/'+code+'/vote',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({voter,choice:c})});if(r.ok){room=await r.json();mine[room.round]=c;draw()}}catch{msg.textContent=S.off}}
async function tick(){try{const r=await fetch('/api/rooms/'+code);if(r.status===404){msg.textContent=S.gone;opts.replaceChildren();return}room=await r.json();draw()}catch{msg.textContent=S.off}setTimeout(tick,2000)}
tick();
</script>`, `
.opt{position:relative;overflow:hidden;display:flex;justify-content:space-between;align-items:center;width:100%;margin:14px 0;padding:22px 18px;font-size:22px;text-align:left;background:#fff}
.opt:before{content:"";position:absolute;inset:0 auto 0 0;width:var(--w,0);background:var(--c);opacity:.55;transition:width .4s}.opt>*{position:relative}
.o0{--c:var(--mint)}.o1{--c:var(--mustard)}.o2{--c:var(--tomato)}.opt[aria-pressed=true]{outline:5px solid var(--ink);outline-offset:3px}.opt:disabled{filter:grayscale(1);opacity:.6;cursor:default}`);
}

export function deletePage(lang: Lang): string {
  const fr = lang === 'fr';
  return shell(lang, fr ? 'Supprimer mon compte' : 'Delete my account', `
<h1>${fr ? 'Supprimer mon compte' : 'Delete my account'}</h1>
<p>${fr
    ? 'La suppression est immédiate et définitive : e-mail, progression, parties et transcriptions. Les achats ne seront plus accessibles. Seuls les reçus de paiement, sans lien avec toi, sont conservés pour la comptabilité.'
    : 'Deletion is immediate and permanent: email, progress, games and transcripts. Purchases will no longer be accessible. Only payment receipts, no longer linked to you, are kept for accounting.'}</p>
<p>${fr ? 'Tu peux aussi le faire dans le jeu : Réglages, puis « Supprimer mes données ».' : 'You can also do it in the game: Settings, then “Delete my data”.'}</p>
<form id="f"><label>E-mail<input name="email" type="email" autocomplete="email" required></label>
<label>${fr ? 'Mot de passe' : 'Password'}<input name="password" type="password" autocomplete="current-password" required></label>
<button style="background:var(--tomato)">${fr ? 'Supprimer définitivement' : 'Delete permanently'}</button></form><p id="m" role="status"></p>
<p>${fr ? 'Mot de passe oublié, ou compte invité ? Écris à' : 'Forgot your password, or playing as a guest? Write to'} <a href="mailto:${config.contactEmail}">${config.contactEmail}</a>.</p>
<script>
f.onsubmit=async e=>{e.preventDefault();const d=Object.fromEntries(new FormData(f));
const r=await fetch('/api/auth/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(d)});
if(!r.ok){m.textContent=${JSON.stringify(fr ? 'E-mail ou mot de passe incorrect.' : 'Wrong email or password.')};return}
const {token}=await r.json();const x=await fetch('/api/me',{method:'DELETE',headers:{authorization:'Bearer '+token}});
m.textContent=x.ok?${JSON.stringify(fr ? 'Compte supprimé. Officiellement, tu n’as jamais été ici.' : 'Account deleted. Officially, you were never here.')}:${JSON.stringify(fr ? 'La suppression a échoué. Réessaie dans un instant.' : 'Deletion failed. Try again in a moment.')};if(x.ok)f.reset()}
</script>`);
}

export function privacyPage(lang: Lang): string {
  const mail = `<a href="mailto:${config.contactEmail}">${config.contactEmail}</a>`;
  if (lang === 'fr') {
    return shell(lang, 'Confidentialité', `
<h1>Politique de confidentialité</h1><p>Dernière mise à jour : 25 décembre 2026.</p>
<p>En bref : pas de pub, pas de revente de données, pas d’enregistrement de ta voix sur nos serveurs.</p>
<h2>Ta voix</h2><p>Quand tu actives le micro, la reconnaissance vocale est faite par le service de ton appareil ou de ton navigateur (par exemple celui de Google sur Android et Chrome, ou celui d’Apple sur Safari), selon ses propres règles. Notre serveur ne reçoit que le texte. Tu peux jouer entièrement au clavier.</p>
<h2>Ce que nous stockons</h2><p>Un identifiant de joueur aléatoire, ta progression, tes parties avec leurs transcriptions, et tes achats. Si tu crées un compte : ton e-mail et une empreinte chiffrée de ton mot de passe. Si tu signales une réponse : le texte signalé.</p>
<h2>L’intelligence artificielle</h2><p>Les suspects sont joués par un modèle d’IA. Le texte de tes questions et le contexte de l’affaire sont envoyés à notre prestataire, Anthropic, uniquement pour générer les réponses. Ton e-mail et ton identifiant ne lui sont pas transmis. Évite de donner des informations personnelles aux suspects : ils mentent, et ils sont bavards.</p>
<h2>Paiements</h2><p>Les paiements sont traités par Google Play sur Android et par Stripe sur le web. Nous ne voyons jamais ton numéro de carte. Nous gardons la référence de l’achat pour te rendre tes affaires sur tous tes appareils.</p>
<h2>Vote du public</h2><p>Voter sur une page de streamer ne demande aucun compte. Un identifiant aléatoire est gardé dans ton navigateur pour ne compter qu’un vote. Si un streamer branche le chat Twitch, les messages sont lus dans son navigateur et ne passent pas par notre serveur.</p>
<h2>Durées</h2><p>Compte et parties : jusqu’à ce que tu les supprimes. Salons de vote : 24 heures environ. Reçus de paiement : durée légale de conservation comptable, sans lien avec toi après suppression du compte.</p>
<h2>Âge</h2><p>Le jeu s’adresse aux 13 ans et plus. Nous ne collectons pas sciemment de données d’enfants plus jeunes. Dans les pays où l’âge du consentement numérique est plus élevé, demande l’accord d’un parent.</p>
<h2>Tes droits</h2><p>Accès, rectification, effacement, opposition et portabilité : écris à ${mail}. La suppression est aussi disponible dans les paramètres du jeu et sur <a href="/delete-account">cette page</a>. Tu peux saisir la CNIL, ou l’autorité de ton pays.</p>
<h2>Base légale</h2><p>L’exécution du service que tu demandes (jouer, acheter, retrouver ta progression) et notre intérêt légitime à protéger le jeu contre les abus.</p>`);
  }
  return shell(lang, 'Privacy', `
<h1>Privacy Policy</h1><p>Last updated: 25 December 2026.</p>
<p>In short: no ads, no data sales, no recording of your voice on our servers.</p>
<h2>Your voice</h2><p>When you turn on the mic, speech recognition is done by your device’s or browser’s own service (for example Google’s on Android and Chrome, or Apple’s on Safari), under its own terms. Our server only receives text. You can play entirely by keyboard.</p>
<h2>What we store</h2><p>A random player ID, your progress, your games with their transcripts, and your purchases. If you create an account: your email and a hashed password. If you report a reply: the reported text.</p>
<h2>Artificial intelligence</h2><p>The suspects are played by an AI model. The text of your questions and the case context are sent to our provider, Anthropic, only to generate replies. Your email and player ID are not shared with it. Avoid telling the suspects anything personal: they lie, and they gossip.</p>
<h2>Payments</h2><p>Payments are processed by Google Play on Android and by Stripe on the web. We never see your card number. We keep the purchase reference so your cases follow you across devices.</p>
<h2>Audience votes</h2><p>Voting on a streamer’s page needs no account. A random ID stays in your browser so each person counts once. If a streamer connects Twitch chat, messages are read in their browser and never reach our server.</p>
<h2>Retention</h2><p>Account and games: until you delete them. Voting rooms: about 24 hours. Payment receipts: as long as accounting law requires, unlinked from you once your account is deleted.</p>
<h2>Age</h2><p>The game is for ages 13 and up. We do not knowingly collect data from younger children. Where the age of digital consent is higher, ask a parent first.</p>
<h2>Your rights</h2><p>Access, correction, deletion, objection and portability: write to ${mail}. You can also delete your account in the game settings or on <a href="/delete-account">this page</a>. You may complain to your local data protection authority.</p>
<h2>Legal basis</h2><p>Providing the service you ask for (playing, buying, keeping your progress) and our legitimate interest in protecting the game from abuse.</p>`);
}

export function termsPage(lang: Lang): string {
  const mail = `<a href="mailto:${config.contactEmail}">${config.contactEmail}</a>`;
  return lang === 'fr'
    ? shell(lang, 'Conditions', `
<h1>Conditions d’utilisation</h1><p>Dernière mise à jour : 25 décembre 2026.</p>
<h2>Le jeu</h2><p>Totally Not Guilty est une fiction comique pour les 13 ans et plus. Les répliques des suspects sont improvisées par une IA : elles peuvent être fausses, absurdes ou de mauvaise foi. Ne t’en sers jamais comme information ou conseil.</p>
<h2>Signaler</h2><p>Si une réponse te semble choquante, touche le drapeau à côté : elle nous est transmise.</p>
<h2>Achats</h2><p>Les affaires et packs sont des contenus numériques, payés une fois, liés à ton compte et utilisables sur Android et sur le web. Sur le web, tu demandes l’accès immédiat au contenu et tu renonces à ton droit de rétractation une fois l’affaire commencée. En cas de problème : ${mail}. Sur Android, les remboursements suivent les règles de Google Play.</p>
<h2>Streaming et clips</h2><p>Tu peux diffuser, filmer, publier et monétiser tes parties. C’est même un peu le but.</p>
<h2>Règles</h2><p>Pas de triche, d’attaque du service, ni de tentative de faire produire à l’IA des contenus haineux, sexuels ou illégaux. Nous pouvons bloquer un compte qui abuse.</p>
<h2>Responsabilité</h2><p>Le service est fourni en l’état. Rien ici ne limite les droits que la loi donne aux consommateurs.</p>`)
    : shell(lang, 'Terms', `
<h1>Terms of Use</h1><p>Last updated: 25 December 2026.</p>
<h2>The game</h2><p>Totally Not Guilty is comic fiction for ages 13 and up. Suspects’ lines are improvised by an AI: they may be wrong, absurd or in bad faith. Never treat them as information or advice.</p>
<h2>Reporting</h2><p>If a reply is offensive, tap the flag next to it and it is sent to us.</p>
<h2>Purchases</h2><p>Cases and packs are digital content, paid once, tied to your account and usable on Android and the web. On the web you ask for immediate access and waive your right of withdrawal once the case has started. Any problem: ${mail}. On Android, refunds follow Google Play’s rules.</p>
<h2>Streaming and clips</h2><p>You may stream, film, publish and monetise your games. That’s kind of the point.</p>
<h2>Rules</h2><p>No cheating, attacking the service, or trying to make the AI produce hateful, sexual or illegal content. We may block abusive accounts.</p>
<h2>Liability</h2><p>The service is provided as is. Nothing here limits your statutory consumer rights.</p>`);
}
