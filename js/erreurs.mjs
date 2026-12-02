/* Les messages d'erreur de bash, expliqués en français, avec la ligne du script quand on peut la trouver. */

const MOTS = { FI: 'fi', DONE: 'done', DO: 'do', THEN: 'then', ESAC: 'esac', RBRACE: '}', LBRACE: '{', RPAREN: ')', IN: 'in', EOF: 'la fin du fichier' };
const OUVRANT = { fi: 'if', done: 'for / while', esac: 'case', '}': '{ (une fonction ?)', do: 'for / while', then: 'if' };

/* Les commandes qui existent sur ton PC mais pas dans le bash de l'app. */
export const ABSENTES = ['ps', 'kill', 'killall', 'top', 'chown', 'chgrp', 'useradd', 'usermod', 'userdel', 'adduser', 'passwd', 'su', 'sudo',
  'at', 'vi', 'vim', 'nano', 'less', 'more', 'man', 'bc', 'wget', 'ssh', 'scp', 'apt', 'systemctl', 'service', 'mount', 'df', 'free', 'uptime', 'nohup', 'jobs', 'bg', 'fg', 'zip', 'unzip', 'locate', 'plocate', 'updatedb', 'whereis', 'lsof', 'netstat', 'ping', 'ifconfig', 'ip', 'hostnamectl', 'shuf', 'xz', 'zstd', 'shellcheck', 'flock', 'pgrep', 'vimtutor'];

function lignesOu(code, mot) {
  const re = new RegExp('(^|[\\s;|&(`$])' + mot.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '(?=$|[\\s;|&)])');
  const res = [];
  code.split('\n').forEach((l, i) => { if (!/^\s*#/.test(l) && re.test(l)) res.push(i + 1); });
  return res;
}

/* Le dernier bloc resté ouvert (if sans fi, for sans done…) : { mot, fin, ligne }, ou null. Lecture simple, mot à mot. */
function blocOuvert(code) {
  const FIN = { if: 'fi', for: 'done', while: 'done', until: 'done', select: 'done', case: 'esac', '{': '}' };
  const pile = [];
  (code || '').split('\n').forEach((l, i) => {
    const propre = l.replace(/'[^']*'|"(?:[^"\\]|\\.)*"/g, '""').replace(/(^|\s)#.*$/, '');
    const mots = propre.split(/[\s;&|()]+/).filter(Boolean);
    mots.forEach((w, k) => {
      const debut = k === 0 || /^(then|do|else|elif|\{|!)$/.test(mots[k - 1]) || /[;&|(]\s*$/.test(propre.slice(0, propre.indexOf(w)));
      if (FIN[w] && (debut || w === '{')) pile.push({ mot: w, fin: FIN[w], ligne: i + 1 });
      else if (['fi', 'done', 'esac', '}'].includes(w)) {
        for (let j = pile.length - 1; j >= 0; j--) if (pile[j].fin === w) { pile.splice(j); break; }
      }
    });
  });
  return pile.length ? pile[pile.length - 1] : null;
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
  if ((m = t.match(/syntax error near unexpected token `([^']*)'/))) {
    const mot = m[1];
    const ligne = +((t.match(/line (\d+):/) || [])[1] || 0);
    let ex;
    if (OUVRANT[mot]) ex = `« ${mot} » arrive sans être attendu : il ferme un ${OUVRANT[mot]} qui n'a pas été ouvert ou pas fini (un « then » ou un « do » manque avant ?), ou il y en a un de trop.`;
    else if (mot === ';' || mot === ';;') ex = `Un « ${mot} » mal placé (par exemple « else; » ou « then; ») : rien ne doit le précéder à cet endroit.`;
    else if (mot === '(' || mot === ')') ex = `Une parenthèse que bash n'attendait pas : pour l'afficher, mets le texte entre guillemets ("…").`;
    else ex = `bash ne s'attendait pas à « ${mot} » ici : il manque sans doute « then » après la condition d'un if, ou « do » après un for / while, juste avant.`;
    return { explication: ex, ligne };
  }
  if (/syntax error: unexpected end of file/.test(t)) {
    const o = blocOuvert(src);
    if (o) return { explication: `Le « ${o.mot} » de la ligne ${o.ligne} n'est jamais fermé : il manque « ${o.fin} » avant la fin du script.`, ligne: o.ligne };
    return { explication: 'Le script s\'arrête alors qu\'un bloc est encore ouvert : un if sans fi, un for / while sans done, un case sans esac ou une fonction sans }.', ligne: 0 };
  }
  if (/syntax error in conditional expression|syntax error near `/.test(t)) {
    return { explication: '[[ … ]] mal fermé ou mal écrit : il faut « ]] » (deux crochets), avec une espace avant.', ligne: +((t.match(/line (\d+):/) || [])[1] || 0) };
  }
  if ((m = t.match(/\[: (.*): integer expression expected/))) return { explication: `-eq, -lt, -gt… comparent des nombres, et « ${m[1]} » n'en est pas un. Pour comparer du texte : = ou !=.`, ligne: 0 };
  if (/\[: .*unary operator expected/.test(t)) return { explication: 'Une variable vide sans guillemets disparaît : [ $x -eq 0 ] devient [ -eq 0 ]. Mets-la entre guillemets : [ "$x" -eq 0 ] (ou utilise [[ … ]]).', ligne: 0 };
  if (/\[: too many arguments/.test(t)) return { explication: 'Une variable qui contient des espaces, sans guillemets, se coupe en plusieurs mots : [ $x = "a b" ] reçoit trop d\'arguments. Écris [ "$x" = "a b" ].', ligne: 0 };
  if (/\[: .*binary operator expected/.test(t)) return { explication: 'Entre les deux valeurs, [ attend un opérateur (=, !=, -eq, -lt…) : une variable sans guillemets qui contient des espaces ?', ligne: 0 };
  if (/\[: missing `\]'/.test(t)) return { explication: 'Le ] de fin manque, ou il est collé au mot d\'avant : il faut une espace avant ] : [ "$a" = 1 ].', ligne: 0 };
  if (/execution deadline/.test(t)) return { explication: 'Le script tournait encore au bout de 10 secondes : une boucle sans fin (avec sleep ?) ou un read qui attend une réponse ? L\'app l\'a arrêté ; ce qui s\'était déjà affiché est au-dessus.', ligne: 0 };
  if (/readonly variable/.test(t)) return { explication: 'Cette variable est en lecture seule (readonly ou declare -r) : on ne peut plus la changer.', ligne: 0 };
  if ((m = t.match(/`([^']*)': not a valid identifier/))) return { explication: `« ${m[1]} » n'est pas un nom de variable valable : lettres, chiffres et _ seulement, sans commencer par un chiffre, sans espace ni tiret.`, ligne: 0 };
  if (/numeric argument required/.test(t)) return { explication: 'exit (ou return) attend un nombre entre 0 et 255.', ligne: 0 };
  if (/ambiguous redirect/.test(t)) return { explication: 'La redirection (> ou <) vise une variable vide ou qui contient des espaces : mets-la entre guillemets, > "$fichier".', ligne: 0 };
  if (/-r not specified; omitting directory/.test(t)) return { explication: 'cp ne copie un dossier qu\'avec -r : cp -r dossier destination.', ligne: 0 };
  if (/invalid mode/.test(t)) return { explication: 'chmod n\'a pas compris les droits : en chiffres (755, 644) ou en lettres (u+x, go-w).', ligne: 0 };
  if (/invalid arithmetic operator/.test(t)) return { explication: 'bash ne calcule qu\'avec des nombres entiers : pas de virgule ni de point dans $(( … )). Pour des décimales : awk \'BEGIN { print 3.5 + 1 }\'.', ligne: 0 };
  if (/bad array subscript/.test(t)) return { explication: 'Cette case du tableau n\'existe pas (indice négatif trop grand ?).', ligne: 0 };
  if (/iteration limit exceeded|work limit exceeded/.test(t)) return { explication: 'Limite de l\'app (100 000 tours) : sur ton PC, la commande irait jusqu\'au bout.', ligne: 0 };
  if ((m = t.match(/unexpected EOF while looking for matching [`'](.)'/))) {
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
    // « ls: cannot access 'fantome': … » : le nom est entre apostrophes
    const nom = (m[2].match(/^cannot (?:access|open|stat) '(.*)'$/) || [])[1] || m[2].replace(/^'(.*)'$/, '$1');
    const l = lignesOu(src, nom);
    return { explication: `« ${nom} » n'existe pas à cet endroit. Vérifie le nom (majuscules, extension) et le dossier où tu es (pwd, ls).`, ligne: l[0] || 0 };
  }
  if ((m = t.match(/No such file or directory/))) return { explication: 'Ce fichier ou ce dossier n\'existe pas à cet endroit. Vérifie le nom et le dossier où tu es (pwd, ls).', ligne: 0 };
  if ((m = t.match(/([\w$]+): unbound variable/))) {
    const l = lignesOu(src, '$' + m[1]).concat(lignesOu(src, '${' + m[1]));
    return { explication: `La variable « ${m[1]} » est utilisée sans avoir de valeur (set -u l'interdit). Un argument manquant ?`, ligne: l[0] || 0 };
  }
  if (/division by 0/.test(t)) return { explication: 'Division par zéro dans un calcul $(( … )) : le diviseur vaut 0 (une variable vide compte pour 0).', ligne: 0 };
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
    // « ./s.sh: line 4: `fi' » : la ligne fautive que bash recopie, rattachée à l'erreur juste avant
    if (res.length && /^[\w./~-]+: line \d+: `[\s\S]*'$/.test(l)) { res[res.length - 1].texte += '\n' + l; continue; }
    const e = expliquer(l, code);
    // la ligne que bash donne lui-même (« ./script.sh: line 3: … »), si l'explication n'en a pas trouvé
    const lb = l.match(/^(?:[\w./~-]+): line (\d+): /);
    if (!e.ligne && lb) e.ligne = +lb[1];
    res.push(Object.assign({ texte: l.replace(/^bash: syntax error: Parse error at \d+:\d+: /, 'bash: erreur de syntaxe : ') }, e));
  }
  return res;
}
