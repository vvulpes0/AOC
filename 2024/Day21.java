import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.NoSuchElementException;
import java.util.Scanner;
import java.util.Set;
public class Day21 {
	private static Map<Character, Map<Character, Character>> k1;
	private static Map<Character, Map<Character, Character>> k2;
	public static void main(String[] args) {
		init();
		Scanner in = new Scanner(System.in);
		List<String> targets = new ArrayList<>();
		while (in.hasNextLine()) targets.add(in.nextLine());
		Pair<Long,Long> p = go(3, 26, targets);
		System.out.print(p.x);
		System.out.print("\t");
		System.out.println(p.y);
	}

	private static Map<Character, Character> feed(String s) {
		Map<Character, Character> h = new HashMap<>();
		for (int i = 0; i < s.length(); i += 2) {
			h.put(s.charAt(i), s.charAt(i + 1));
		}
		return h;
	}
	private static void init() {
		k1 = new HashMap<>();
		k1.put('0', feed("^2>A"));
		k1.put('1', feed("^4>2"));
		k1.put('2', feed("<1v0^5>3"));
		k1.put('3', feed("<2vA^6"));
		k1.put('4', feed("v1^7>5"));
		k1.put('5', feed("<4v2^8>6"));
		k1.put('6', feed("<5v3^9"));
		k1.put('7', feed("v4>8"));
		k1.put('8', feed("<7v5>9"));
		k1.put('9', feed("<8v6"));
		k1.put('A', feed("<0^3"));

		k2 = new HashMap<>();
		k2.put('<', feed(">v"));
		k2.put('v', feed("<<^^>>"));
		k2.put('^', feed("vv>A"));
		k2.put('>', feed("<v^A"));
		k2.put('A', feed("<^v>"));
	}

	private static List<String> find(
			Map<Character, Map<Character, Character>> keypad,
			char source,
			char target) {
		List<SCD> queue = new ArrayList<>();
		List<String> options = new ArrayList<>();
		Integer maxdist = null;
		queue.add(new SCD("", source, 0));
		for (int i = 0; i < queue.size(); i++) {
			SCD scd = queue.get(i);
			String s = scd.s;
			char at = scd.c;
			int distance = scd.d;
			if (maxdist != null && distance > maxdist) {
				return options;
			}
			if (at == target) {
				options.add(s + "A");
				maxdist = distance;
			}
			for (Entry<Character, Character> e :
			     keypad.get(at).entrySet()) {
				char d = e.getKey();
				char t = e.getValue();
				queue.add(new SCD(s + d, t, distance + 1));
			}
		}
		return options;
	}
	private static List<String> typeout(
			String s,
			Map<Character, Map<Character, Character>> keypad) {
		char at = 'A';
		List<String> out = new ArrayList<>();
		out.add("");
		for (int i = 0; i < s.length(); i++) {
			char target = s.charAt(i);
			List<String> bout = new ArrayList<>();
			for (String x : find(keypad, at, target)) {
				for (String b : out) {
					bout.add(b + x);
				}
			}
			out = bout;
			at = target;
		}
		Integer minlen = null;
		for (String b : out) {
			int len = b.length();
			if (minlen == null || len < minlen) minlen = len;
		}
		Iterator<String> iter = out.iterator();
		while (iter.hasNext()) {
			String b = iter.next();
			if (!minlen.equals(b.length())) iter.remove();
		}
		return out;
	}
	public static Set<String> chunks(Map<String, List<String>> d) {
		Set<String> out = new HashSet<>();
		for (List<String> ss : d.values()) {
			for (String s : ss) {
				for (String chunk : new Chunker(s)) {
					out.add(chunk);
				}
			}
		}
		return out;
	}
	public static boolean expand(Map<String, List<String>> d) {
		boolean changed = false;
		for (String chunk : chunks(d)) {
			if (!d.containsKey(chunk)) {
				changed = true;
				d.put(chunk, typeout(chunk, k2));
			}
		}
		return changed;
	}
	public static long cost(String s, Map<String, Long> d) {
		long out = 0;
		for (String chunk : new Chunker(s)) {
			out += d.get(chunk);
		}
		return out;
	}
	private static Map<String, Long> contract(
			Map<String, List<String>> d,
			Map<String, Long> cs) {
		Map<String, Long> out = new HashMap<>();
		for (Entry<String, List<String>> e : d.entrySet()) {
			String k = e.getKey();
			List<String> ss = e.getValue();
			long mincost = cost(ss.get(0), cs);
			for (String s : ss) {
				long c = cost(s, cs);
				if (c < mincost) mincost = c;
			}
			out.put(k, mincost);
		}
		return out;
	}
	private static long complexity(String s, Map<String, Long> cs) {
		String x = s.substring(0, s.length() - 1); // drop A
		long v = Long.valueOf(x, 10);
		return v * cs.get(s);
	}

	private static Pair<Long,Long> go(
			int nbotsA,
			int nbotsB,
			Iterable<String> ss) {
		Map<String, List<String>> commands = new HashMap<>();
		Map<String, Long> costs = new HashMap<>();
		for (String s : ss) commands.put(s, typeout(s, k1));
		while (expand(commands));

		for (Entry<String, List<String>> e : commands.entrySet()) {
			costs.put(e.getKey(),
			          (long)e.getValue().get(0).length());
		}
		/* one bot down */
		nbotsA--; nbotsB--;
		int i = 0;

		for (; i < nbotsA; i++) {
			costs = contract(commands, costs);
		}
		long partA = 0;
		for (String s : ss) partA += complexity(s, costs);

		for (; i < nbotsB; i++) {
			costs = contract(commands, costs);
		}
		long partB = 0;
		for (String s : ss) partB += complexity(s, costs);

		return new Pair<>(partA, partB);
	}

	private static class Pair<A,B> {
		private A x;
		private B y;
		public Pair(A a, B b) { x = a; y = b; }
	}
	private static class SCD {
		private String s;
		private char c;
		private int d;
		public SCD(String st, char ch, int di) {
			s = st; c = ch; d = di;
		}
	}
	private static class Chunker implements Iterable<String> {
		private String s;
		public Chunker(String string) { s = string; }
		public Iterator<String> iterator() { return new ChunkIter(); }
		private class ChunkIter implements Iterator<String> {
			private int index;
			public ChunkIter() { index = 0; }
			public boolean hasNext() {
				return (index < s.length());
			}
			public String next() {
				if (!hasNext()) {
					throw new NoSuchElementException();
				}
				int nextA = s.indexOf('A', index);
				String out = "";
				if (nextA < 0) {
					out = s.substring(index, s.length());
					index = s.length();
					return out;
				}
				out = s.substring(index, nextA + 1);
				index = nextA + 1;
				return out;
			}
		}
	}
}
