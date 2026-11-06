import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.Scanner;
import java.util.Set;
import java.util.SortedSet;
import java.util.TreeSet;
public class Day23 {
	public static void main(String[] args) {
		Scanner in = new Scanner(System.in).useDelimiter("[-\r\n]+");

		/* read connections */
		Map<String,Set<String>> connections = new HashMap<>();
		while (in.hasNext()) {
			String x = in.next();
			String y = in.next();
			connections.putIfAbsent(x, new HashSet<>());
			connections.putIfAbsent(y, new HashSet<>());
			connections.get(x).add(y);
			connections.get(y).add(x);
		}

		/* find K3 embeddings */
		Set<Triple<String>> triples = new HashSet<>();
		for (Entry<String, Set<String>> e : connections.entrySet()) {
			String x = e.getKey();
			Set<String> ys = e.getValue();
			for (String y : ys) {
				for (String z : connections.get(y)) {
					if (connections.get(z).contains(x)) {
						triples.add(new Triple<>(x,y,z));
					}
				}
			}
		}

		/* count t-havers */
		int a = 0;
		for (Triple<String> xyz : triples) {
			if (   xyz.x.charAt(0) == 't'
			    || xyz.y.charAt(0) == 't'
			    || xyz.z.charAt(0) == 't'
			   ) a++;
		}
		System.out.print(a);
		System.out.print("\t");

		/* find maximum clique */
		Set<SortedSet<String>> blobs = bk(connections);
		Iterator<SortedSet<String>> iter = blobs.iterator();
		SortedSet<String> b = iter.next();
		int maxsize = b.size();
		while (iter.hasNext()) {
			SortedSet<String> t = iter.next();
			if (t.size() > maxsize) {
				maxsize = t.size();
				b = t;
			}
		}

		/* print it, comma-separated */
		Iterator<String> siter = b.iterator();
		System.out.print(siter.next());
		while (siter.hasNext()) {
			System.out.print(",");
			System.out.print(siter.next());
		}
		System.out.println();
	}

	/* helpers */
	/* Bron-Kerbosch Algorithm for finding maximum cliques */
	private static<T> Set<SortedSet<T>> bk(Map<T,Set<T>> g) {
		Set<SortedSet<T>> blobs = new HashSet<>();
		bk(g, blobs,
		   new HashSet<>(), g.keySet(), new HashSet<>());
		return blobs;
	}
	private static<T> void bk(
			Map<T,Set<T>> g,
			Set<SortedSet<T>> blobs,
			Set<T> r, Set<T> p, Set<T> x) {
		if (p.isEmpty() && x.isEmpty()) {
			blobs.add(new TreeSet<>(r));
		}
		List<T> verts = new ArrayList<>(p);
		for (T v : verts) {
			Set<T> c = g.get(v);
			Set<T> nr = new TreeSet<>(r); nr.add(v);
			Set<T> np = new TreeSet<>(p); np.retainAll(c);
			Set<T> nx = new TreeSet<>(x); nx.retainAll(c);
			bk(g, blobs, nr, np, nx);
			p.remove(v);
			x.add(v);
		}
	}

	private static class Triple<E extends Comparable<? super E>> {
		public E x;
		public E y;
		public E z;
		public Triple(E a, E b, E c) {
			if (a.compareTo(b) > 0) {
				E t = a; a = b; b = t;
			}
			if (a.compareTo(c) > 0) {
				E t = a; a = c; c = t;
			}
			if (b.compareTo(c) > 0) {
				E t = b; b = c; c = t;
			}
			x = a;
			y = b;
			z = c;
		}
		public int hashCode() {
			return x.hashCode() ^ y.hashCode() ^ z.hashCode();
		}
		public boolean equals(Object o) {
			if (getClass() != o.getClass()) return false;
			Triple<?> other = (Triple<?>)o;
			if (!x.equals(other.x)) return false;
			if (!y.equals(other.y)) return false;
			if (!z.equals(other.z)) return false;
			return true;
		}
	}
}
