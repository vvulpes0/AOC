import java.util.ArrayList;
import java.util.List;
import java.util.Scanner;
public class Day25 {
	private static int length = 5;

	public static void main(String[] args) {
		List<Integer[]> locks = new ArrayList<>();
		List<Integer[]> keys  = new ArrayList<>();
		read(new Scanner(System.in), locks, keys);
		int a = 0;
		for (Integer[] lock : locks) {
			for (Integer[] key : keys) if (fit(lock, key)) a++;
		}
		System.out.println(a);
	}

	private static boolean fit(Integer[] lock, Integer[] key) {
		for (int i = 0; i < length; i++) {
			if (lock[i] + key[i] > 5) return false;
		}
		return true;
	}

	private static void read(
			Scanner in,
			List<Integer[]> locks,
			List<Integer[]> keys) {
		while (in.hasNextLine()) {
			if (in.nextLine().charAt(0) == '#') {
				locks.add(nextLock(in));
			} else {
				keys.add(nextKey(in));
			}
		}
	}

	private static Integer[] nextLock(Scanner in) {
		Integer heights[] = new Integer[length];
		int height = 0;
		while (in.hasNextLine()) {
			String line = in.nextLine();
			if (line.equals("")) return heights;
			for (int i = 0; i < length; i++) {
				if (heights[i] != null) continue;
				if (line.charAt(i) == '.') heights[i] = height;
			}
			height++;
		}
		return heights;
	}

	private static Integer[] nextKey(Scanner in) {
		Integer heights[] = new Integer[length];
		int height = 5;
		while (in.hasNextLine()) {
			String line = in.nextLine();
			if (line.equals("")) return heights;
			for (int i = 0; i < length; i++) {
				if (heights[i] != null) continue;
				if (line.charAt(i) == '#') heights[i] = height;
			}
			height--;
		}
		return heights;
	}
}
