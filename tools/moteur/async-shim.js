export class AsyncLocalStorage { constructor() { this.s = undefined; } run(store, fn, ...a) { const p = this.s; this.s = store; try { return fn(...a); } finally { this.s = p; } } getStore() { return this.s; } enterWith(s) { this.s = s; } disable() {} }
export default { AsyncLocalStorage };
