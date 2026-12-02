/* Les messages d'erreur de bash, expliqués en français, avec la ligne du script quand on peut la trouver. */

const MOTS = { FI: 'fi', DONE: 'done', DO: 'do', THEN: 'then', ESAC: 'esac', RBRACE: '}', LBRACE: '{', RPAREN: ')', IN: 'in', EOF: 'la fin du fichier' };
const OUVRANT = { fi: 'if', done: 'for / while', esac: 'case', '}': '{ (une fonction ?)', do: 'for / while', then: 'if' };

/* Les commandes qui existent sur ton PC mais pas dans le bash de l'app. */
export const ABSENTES = ['ps', 'kill', 'killall', 'top', 'chown', 'chgrp', 'id', 'groups', 'useradd', 'usermod', 'userdel', 'adduser', 'passwd', 'su', 'sudo',
  'crontab', 'at', 'vi', 'vim', 'nano', 'less', 'more', 'man', 'bc', 'wget', 'ssh', 'scp', 'apt', 'systemctl', 'service', 'mount', 'df', 'free', 'uptime', 'nohup', 'jobs', 'bg', 'fg', 'zip', 'unzip', 'locate', 'plocate', 'updatedb', 'whereis', 'lsof', 'netstat', 'ping', 'ifconfig', 'ip', 'hostnamectl', 'shuf', 'xz', 'zstd', 'shellcheck', 'flock', 'pgrep', 'vimtutor'];

function lignesOu(code, mot) {
  const re = new RegExp('(^|[\\s;|&(`$])' + mot.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '(?=$|[\\s;|&)])');
  const res = [];
  code.split('\n').forEach((l, i) => { if (!/^\s*#/.test(l) && re.test(l)) res.push(i + 1); });
  return res;
}

/* Une erreur : { texte, explication, ligne } (ligne : numéro dans le script, ou 0). */
export function expliquer(ligneErreur, code) {
  const t = ligneErreur.trim();
  const src = code || '';
  let m;
  if ((m = t.match(/Parse error at (\d+):(\d+): Expected (\w+), got (\w+)/))) {
    const attendu = MOTS[m[3]] || m[3].toLowerCase();
    const trouve = MOTS[m[4]] || m[4].toLowerCase();
    const ligne = +m[1];
    let ex;
    if (m[4] === 'EOF') ex = `Il manque « ${attendu} » : un ${OUVRANT[attendu] || 'bloc'} n'est pas fermé avant la fin du script.`;
    else ex = `bash attendait « ${attendu} » et a trouvé « ${trouve} »` + (attendu === 'then' ? ' : il manque « ; then » (ou « then » à la ligne) après la condition du if.' : '.');
    return { explication: ex, ligne: m[4] === 'EOF' ? 0 : ligne };
  }
  if ((m = t.match(/Parse error at (\d+):\d+: syntax error near unexpected token `([^']*)'/))) {
    const mot = m[2];
    return { explication: `« ${mot} » arrive sans être attendu : il ferme un ${OUVRANT[mot] || 'bloc'} qui n'a pas été ouvert, ou il y en a un de trop.`, ligne: +m[1] };
  }
  if ((m = t.match(/unexpected EOF while looking for matching [`']([^']+)'/))) {
    return { explication: `Un ${m[1] === '"' ? 'guillemet " ' : m[1] === "'" ? "guillemet ' " : '« ' + m[1] + ' » '}n'est jamais refermé.`, ligne: (t.match(/line (\d+)/) || [])[1] ? +t.match(/line (\d+)/)[1] : 0 };
  }
  if ((m = t.match(/operand expected \(error token is "([^"]*)"\)/))) {
    return { explication: `Calcul incomplet dans $(( … )) : il manque un nombre près de « ${m[1]} ».`, ligne: 0 };
  }
  if ((m = t.match(/(?:^|: )([^:\s]+): command not found/))) {
    const cmd = m[1];
    const lignes = lignesOu(src, cmd);
    if (/^\w+$/.test(cmd) && /=/.test(src.split('\n')[(lignes[0] || 1) - 1] || '') && new RegExp('\\b' + cmd + '\\s+=').test(src)) {
      return { explication: `« ${cmd} = … » : pas d'espace autour du = quand on donne une valeur à une variable. Écris ${cmd}=valeur.`, ligne: lignes[0] || 0 };
    }
    if (ABSENTES.includes(cmd)) {
      return { explication: `« ${cmd} » existe sur ton PC, mais pas dans le bash de cette app. Fais cette partie dans ton terminal Ubuntu.`, ligne: lignes[0] || 0 };
    }
    if (/^\[/.test(cmd) || /\]$/.test(cmd)) {
      return { explication: `« ${cmd} » : il faut des espaces autour de [ et ] : [ "$a" -eq 1 ].`, ligne: lignes[0] || 0 };
    }
    return { explication: `La commande « ${cmd} » n'existe pas. Faute de frappe ? Une variable sans $ ? (Sur ton PC, un script de ton dossier se lance avec ./nom.sh.)`, ligne: lignes[0] || 0 };
  }
  if ((m = t.match(/^(?:bash: )?(?:line \d+: )?([\w./-]+): ([^:]+): No such file or directory/))) {
    const nom = m[2];
    const l = lignesOu(src, nom);
    return { explication: `« ${nom} » n'existe pas à cet endroit. Vérifie le nom (majuscules, extension) et le dossier où tu es (pwd, ls).`, ligne: l[0] || 0 };
  }
  if ((m = t.match(/No such file or directory/))) return { explication: 'Ce fichier ou ce dossier n\'existe pas à cet endroit. Vérifie le nom et le dossier où tu es (pwd, ls).', ligne: 0 };
  if ((m = t.match(/([\w$]+): unbound variable/))) {
    const l = lignesOu(src, '$' + m[1]).concat(lignesOu(src, '${' + m[1]));
    return { explication: `La variable « ${m[1]} » est utilisée sans avoir de valeur (set -u l'interdit). Un argument manquant ?`, ligne: l[0] || 0 };
  }
  if (/division by 0/.test(t)) return { explication: 'Division par zéro dans un calcul $(( … )).', ligne: lignesOu(src, '/').length ? 0 : 0 };
  if (/too many (commands|iterations)|executionLimits|maximum call depth/i.test(t)) {
    return { explication: 'Le script tourne trop longtemps : une boucle sans fin ? (la condition ne devient jamais fausse, ou une fonction s\'appelle elle-même sans arrêt). Il a été arrêté.', ligne: 0 };
  }
  if ((m = t.match(/^-?bash: ([^:]+\.sh|\.\/[^:]+): Permission denied/))) return { explication: `Le script n'a pas le droit d'être lancé (x). Donne-le-lui : chmod u+x ${m[1].replace(/^\.\//, '')}.`, ligne: 0 };
  if (/Permission denied/.test(t)) return { explication: 'Permission refusée : il manque un droit (r pour lire, w pour écrire, x pour lancer ou traverser un dossier). chmod règle les droits ; ls -l les montre.', ligne: 0 };
  if ((m = t.match(/(\w+): value too great for base/))) return { explication: `« ${m[1]} » commence par 0 : bash le lit en octal (base 8), où 8 et 9 n'existent pas. Force la base 10 : $(( 10#$variable )).`, ligne: 0 };
  if (/cannot overwrite existing file/.test(t)) return { explication: 'noclobber est activé (set -o noclobber) : > refuse d\'écraser un fichier qui existe. >| force l\'écrasement.', ligne: 0 };
  if (/File exists/.test(t)) return { explication: 'Ça existe déjà. mkdir -p ne se plaint pas si le dossier existe.', ligne: 0 };
  if (/Directory not empty/.test(t)) return { explication: 'Le dossier n\'est pas vide : rmdir ne supprime que les dossiers vides (rm -r supprime tout, attention).', ligne: 0 };
  if (/Not a directory/.test(t)) return { explication: 'Ce n\'est pas un dossier : c\'est un fichier.', ligne: 0 };
  if (/Is a directory/.test(t)) return { explication: 'C\'est un dossier, pas un fichier.', ligne: 0 };
  if ((m = t.match(/printf: (.*): invalid number/))) return { explication: `printf attendait un nombre et a reçu « ${m[1]} ».`, ligne: 0 };
  if (/can only be used in a function/.test(t)) return { explication: 'local ne s\'utilise que dans une fonction.', ligne: lignesOu(src, 'local')[0] || 0 };
  if (/can only `return'/.test(t)) return { explication: 'return ne s\'utilise que dans une fonction ; pour quitter le script, c\'est exit.', ligne: lignesOu(src, 'return')[0] || 0 };
  if (/shift count out of range/.test(t)) return { explication: 'shift : il n\'y a plus assez d\'arguments.', ligne: 0 };
  if (/bad substitution/.test(t)) return { explication: 'Écriture ${…} incorrecte : vérifie les accolades et ce qu\'il y a dedans.', ligne: 0 };
  return { explication: '', ligne: 0 };
}

/* Toutes les lignes d'erreur (stderr), expliquées et sans doublons. */
export function expliquerTout(stderr, code) {
  const vues = new Set();
  const res = [];
  for (const l of (stderr || '').split('\n')) {
    if (!l.trim() || vues.has(l)) continue;
    vues.add(l);
    const e = expliquer(l, code);
    // la ligne que bash donne lui-même (« ./script.sh: line 3: … »), si l'explication n'en a pas trouvé
    const lb = l.match(/^(?:[\w./~-]+): line (\d+): /);
    if (!e.ligne && lb) e.ligne = +lb[1];
    res.push(Object.assign({ texte: l.replace(/^bash: syntax error: Parse error at \d+:\d+: /, 'bash: erreur de syntaxe : ') }, e));
  }
  return res;
}
