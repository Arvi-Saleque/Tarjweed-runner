"""Make an exported web build ready to be shared (run after web_page.py).

- index.pck is packed (gzip) and cut into parts under 50 MB, because GitHub takes
  no file over 100 MB. The page puts them together again while they come in and
  keeps them in the browser, so the second visit does not download them again.
- open.html is the same game with every level open, for looking at any of them.
  It keeps a save of its own, so a child's stars in index.html stay untouched.

Usage: python3 web_share.py <folder of index.html> <address it will have, ending in />
"""
import gzip
import hashlib
import os
import sys

from web_page import NAME, URL, once

PART = 45_000_000
LOADER = """<script>
(function () { // index.pck comes in packed parts, see .github/scripts/web_share.py
	const PARTS = %d, VERSION = "%s", real = window.fetch.bind(window);
	async function part(i) {
		const url = "game." + VERSION + "." + i + ".gz";
		let store = null;
		try {
			store = await caches.open("tajweed-" + VERSION);
			const kept = await store.match(url);
			if (kept) return kept;
		} catch (e) { store = null; }
		for (let tries = 0; ; tries++) {
			try {
				const got = await real(url);
				if (!got.ok) throw new Error("HTTP " + got.status);
				if (store) got.clone().arrayBuffer().then((all) => store.put(url, new Response(all))).catch(() => {});
				return got;
			} catch (e) {
				if (tries >= 3) throw e;
				await new Promise((r) => setTimeout(r, 1500));
			}
		}
	}
	async function whole() {
		if (!("DecompressionStream" in window)) throw new Error("ব্রাউজারটা পুরোনো। Chrome নতুন করে নিয়ে আবার খুলুন।");
		try { for (const k of await caches.keys()) if (k.startsWith("tajweed-") && k !== "tajweed-" + VERSION) await caches.delete(k); } catch (e) {}
		let i = 0, reader = null;
		return new Response(new ReadableStream({
			async pull(out) {
				for (;;) {
					if (!reader) {
						if (i >= PARTS) return out.close();
						reader = (await part(i++)).body.pipeThrough(new DecompressionStream("gzip")).getReader();
					}
					const { done, value } = await reader.read();
					if (!done) return out.enqueue(value);
					reader = null;
				}
			}
		}));
	}
	window.fetch = (what, how) => what === "index.pck" ? whole() : real(what, how);
}());
</script>
		<script src="index.js"></script>"""
OWN_SAVE = """<script>
(function () { // a save of its own: the game keeps it in IndexedDB
	const real = IDBFactory.prototype.open;
	IDBFactory.prototype.open = function (name, ...more) { return real.call(this, "open" + name, ...more); };
}());
</script>
		"""


def bn(n: int) -> str:
    return "".join("০১২৩৪৫৬৭৮৯"[int(c)] for c in str(n))


def main() -> None:
    folder, address = sys.argv[1], sys.argv[2]
    pack = os.path.join(folder, "index.pck")
    with open(pack, "rb") as f:
        data = f.read()
    version = hashlib.sha256(data).hexdigest()[:10]
    # (equal pieces of the unpacked game; each packs to less than PART)
    count = -(-len(data) // PART)
    size = os.path.getsize(os.path.join(folder, "index.wasm")) // 4      # (GitHub sends the engine packed)
    back = b""
    for i in range(count):
        packed = gzip.compress(data[i * PART:(i + 1) * PART], 9, mtime=0)
        size += len(packed)
        back += gzip.decompress(packed)
        with open(os.path.join(folder, f"game.{version}.{i}.gz"), "wb") as f:
            f.write(packed)
    assert back == data, "the parts do not make the game again"
    os.remove(pack)

    path = os.path.join(folder, "index.html")
    with open(path, encoding="utf-8") as f:
        page = f.read()
    page = page.replace(URL, address)
    page = once(r"প্রথমবার ১৪০ MB-র মতো লাগে", f"প্রথমবার {bn(round(size / 1e7) * 10)} MB-র মতো লাগে, ওয়াইফাই হলে ভালো", page)
    page = once(r'<script src="index\.js"></script>', LOADER % (count, version), page)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(page)
    page = page.replace(NAME, NAME + " (সব লেভেল খোলা)")
    page = once(r'"args":\[\]', '"args":["--","--stage2","--stage3","--open"]', page)
    page = once(r'<script src="index\.js"></script>', OWN_SAVE + '<script src="index.js"></script>', page)
    with open(os.path.join(folder, "open.html"), "w", encoding="utf-8", newline="\n") as f:
        f.write(page)
    print(f"web_share: {count} parts, about {size / 1e6:.0f} MB to download, version {version}")


if __name__ == "__main__":
    main()
