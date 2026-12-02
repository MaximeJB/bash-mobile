// Compare le moteur de l'app (executer, comme « Script libre ») et le vrai bash 5.2 (utilisateur nobody, dossier temporaire)
import { executer } from '../../js/moteur.mjs';
import fs from 'node:fs';
import { spawnSync } from 'node:child_process';
import path from 'node:path';

const cas = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const filtre = process.argv[3];
let n = 0, diff = 0;
for (const c of cas) {
  if (filtre && !c.nom.includes(filtre)) continue;
  n++;
  const args = c.args || '';
  const commande = c.commande || ('./script.sh ' + args);
  const t0 = Date.now();
  const r = await executer({ commande, fichiers: Object.assign({ 'script.sh': c.script }, c.fichiers || {}), executables: ['script.sh'], entree: c.entree || '' });
  const ms = Date.now() - t0;
  // vrai bash
  const d = fs.mkdtempSync('/tmp/bmreel-');
  const maison = path.join(d, 'maxime');
  fs.mkdirSync(maison);
  fs.writeFileSync(path.join(maison, 'script.sh'), c.script);
  for (const [p, t] of Object.entries(c.fichiers || {})) { fs.mkdirSync(path.dirname(path.join(maison, p)), { recursive: true }); fs.writeFileSync(path.join(maison, p), t); }
  fs.chmodSync(path.join(maison, 'script.sh'), 0o755);
  spawnSync('chown', ['-R', 'nobody:nogroup', d]);
  fs.chmodSync(d, 0o755);
  const v = spawnSync('setpriv', ['--reuid=nobody', '--regid=nogroup', '--clear-groups', 'env', '-i', 'HOME=' + maison, 'USER=maxime', 'LANG=C.UTF-8', 'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin', 'bash', '--norc', '--noprofile', '-c', commande],
    { cwd: maison, input: c.entree || '', encoding: 'utf8', timeout: 10000 });
  const norm = (t) => (t || '').split(maison).join('/home/maxime').replace(/^bash: line 1: /gm, '-bash: ').replace(/^bash: /gm, '-bash: ');
  const attendu = { sortie: norm(v.stdout), erreurs: norm(v.stderr), code: v.status };
  const obtenu = { sortie: r.sortie, erreurs: r.erreurs, code: r.code };
  const same = attendu.sortie === obtenu.sortie && attendu.erreurs === obtenu.erreurs && attendu.code === obtenu.code;
  if (!same) diff++;
  console.log(`=== ${same ? 'OK ' : 'DIFF'} ${c.nom} (${ms} ms)`);
  if (!same || process.env.TOUT) {
    for (const k of ['sortie', 'erreurs', 'code']) {
      if (attendu[k] !== obtenu[k] || process.env.TOUT) {
        console.log(`  [${k}] vrai bash :`, JSON.stringify(attendu[k]));
        console.log(`  [${k}] app       :`, JSON.stringify(obtenu[k]));
      }
    }
  }
  spawnSync('rm', ['-rf', d]);
}
console.log(`\n${n} cas, ${diff} différents`);
