export function createRequire() { return (m) => { throw new Error('module ' + m + ' indisponible'); }; }
