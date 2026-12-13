import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { FooterComponent } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const CTX_RE = /(?:\x1b\[[0-9;]*m)*(?:\d+(?:\.\d+)?%|\?)\/\d/;

export default function (pi: ExtensionAPI) {
	let tReq = 0;
	let tFirst = 0;
	let deltas = 0;
	let lastPaint = 0;
	let text = "t/s–";
	let requestRender: () => void = () => {};

	const fmt = (n: number) => (n >= 100 ? n.toFixed(0) : n.toFixed(1));
	const set = (t: string) => {
		text = t;
		requestRender();
	};

	pi.on("session_start", (_event, ctx) => {
		if (!ctx.hasUI) return;
		ctx.ui.setFooter((tui, theme, footerData) => {
			requestRender = () => tui.requestRender();
			const session = {
				get state() {
					return { model: ctx.model, thinkingLevel: pi.getThinkingLevel() };
				},
				get model() {
					return ctx.model;
				},
				routedModel: undefined,
				sessionManager: ctx.sessionManager,
				modelRegistry: ctx.modelRegistry,
				modelRuntime: {
					isUsingSubscription: (p: string) =>
						(ctx.modelRegistry as any)?.isUsingSubscription?.(p) ?? false,
				},
				getContextUsage: () => ctx.getContextUsage(),
			};
			const inner = new FooterComponent(session as any, footerData);
			const unsub = footerData.onBranchChange(() => tui.requestRender());
			return {
				dispose() {
					unsub();
					inner.dispose();
				},
				invalidate() {
					inner.invalidate();
				},
				render(width: number): string[] {
					const lines = inner.render(width);
					const i = lines.findIndex((l) => CTX_RE.test(l));
					if (i < 0) return lines;
					const add = text + " ";
					let line = lines[i].replace(CTX_RE, (m) => theme.fg("dim", add) + m);
					const n = visibleWidth(add);
					line = line.replace(new RegExp(` {${n}}(?= {2,})`), "");
					lines[i] = visibleWidth(line) > width ? truncateToWidth(line, width, "") : line;
					return lines;
				},
			};
		});
	});

	pi.on("before_provider_request", () => {
		tReq = Date.now();
		tFirst = 0;
		deltas = 0;
		lastPaint = 0;
		set("pp…");
	});

	pi.on("message_update", (event: any) => {
		const t = event.assistantMessageEvent?.type;
		if (t !== "text_delta" && t !== "thinking_delta" && t !== "toolcall_delta") return;
		const now = Date.now();
		if (!tFirst) tFirst = now;
		deltas++;
		const secs = (now - tFirst) / 1000;
		if (secs > 1 && now - lastPaint > 1000) {
			lastPaint = now;
			set(`~${fmt(deltas / secs)}t/s`);
		}
	});

	pi.on("message_end", (event: any) => {
		const m = event.message;
		if (m?.role !== "assistant" || !tReq) return;
		const now = Date.now();
		const parts: string[] = [];
		const out = m.usage?.output ?? 0;
		if (tFirst && out > 0 && now > tFirst) parts.push(`${fmt(out / ((now - tFirst) / 1000))}t/s`);
		const inp = m.usage?.input ?? 0;
		if (tFirst && inp > 50 && tFirst > tReq) parts.push(`pp${fmt(inp / ((tFirst - tReq) / 1000))}`);
		if (parts.length) set(parts.join(" "));
		tReq = 0;
	});
}
