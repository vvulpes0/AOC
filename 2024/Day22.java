import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.Scanner;
public class Day22 {
	public static void main(String[] args) {
		Scanner in = new Scanner(System.in);
		long a = 0;
		Map<List<Integer>, Long> bdict = new HashMap<>();
		while (in.hasNextInt()) {
			Map<List<Integer>, Long> d = new HashMap<>();
			int secret = in.nextInt();
			List<Integer> window = new ArrayList<>(5);
			List<Integer> deltas = new ArrayList<>(4);
			for (int i = 0; i < 4; i++) {
				window.add(null);
				deltas.add(null);
			}
			window.add(secret%10);
			int i = 0;
			for (; i < 3; i++) {
				secret = evolve(secret);
				int now = secret%10;
				window.remove(0);
				window.add(now);
				deltas.remove(0);
				deltas.add(now - window.get(3));
			}
			for (; i < 2000; i++) {
				secret = evolve(secret);
				int now = secret%10;
				window.remove(0);
				window.add(now);
				deltas.remove(0);
				deltas.add(now - window.get(3));
				List<Integer> dcopy = new ArrayList<>(4);
				for (int j : deltas) dcopy.add(j);
				d.putIfAbsent(dcopy, (long)now);
			}
			a += (long)secret;
			for (Entry<List<Integer>,Long> e : d.entrySet()) {
				List<Integer> k = e.getKey();
				bdict.put(k, bdict.getOrDefault(k, 0L)
				             + e.getValue());
			}
		}
		Iterator<Long> iter = bdict.values().iterator();
		long b = iter.next();
		while (iter.hasNext()) {
			long x = iter.next();
			if (x > b) b = x;
		}
		System.out.print(a);
		System.out.print("\t");
		System.out.println(b);
	}

	private static int evolve(int secret) {
		secret = ((secret <<  6) ^ secret) & 0xFFFFFF;
		secret = ((secret >>  5) ^ secret) & 0xFFFFFF;
		secret = ((secret << 11) ^ secret) & 0xFFFFFF;
		return secret;
	}
}
