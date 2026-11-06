import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Scanner;
import java.util.SortedSet;
import java.util.TreeSet;
public class Day24 {
	public static void main(String[] args) {
		Scanner in = new Scanner(System.in);
		Map<String, Input> inputs = new HashMap<>();
		readInputs(in, inputs);
		Map<String, Node> network = new HashMap<>(inputs);
		readGates(in, network);
		System.out.print(partA(network));
		System.out.print("\t");
		// worked out manually with help from hexatest
		swap(network, "hbs", "kfp");
		swap(network, "dhq", "z18");
		swap(network, "pdg", "z22");
		swap(network, "jcp", "z27");
		System.out.println("dhq,hbs,jcp,kfp,pdg,z18,z22,z27");
		//partB(network);
	}

	private static void swap(
			Map<String, Node> network,
			String x, String y) {
		Node xn = network.get(x);
		Node yn = network.get(y);
		for (Node node : network.values()) node.swap(xn, yn);
		for (Node node : network.values()) node.update();
		network.put(x, yn);
		network.put(y, xn);
	}
	private static void clear(
			Map<String, Input> inputs,
			Map<String, Node> network) {
		for (Input input : inputs.values()) input.setValue(false);
		for (Node node : network.values()) node.update();
	}
	private static void hexatest(
			Map<String, Input> inputs,
			Map<String, Node> network,
			String prev,
			String now) {
		clear(inputs, network);
		inputs.get("x"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);

		clear(inputs, network);
		inputs.get("y"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);

		clear(inputs, network);
		inputs.get("x"+now).setValue(true);
		inputs.get("y"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);

		clear(inputs, network);
		inputs.get("x"+prev).setValue(true);
		inputs.get("y"+prev).setValue(true);
		inputs.get("x"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);

		clear(inputs, network);
		inputs.get("x"+prev).setValue(true);
		inputs.get("y"+prev).setValue(true);
		inputs.get("y"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);

		clear(inputs, network);
		inputs.get("x"+prev).setValue(true);
		inputs.get("y"+prev).setValue(true);
		inputs.get("x"+now).setValue(true);
		inputs.get("y"+now).setValue(true);
		for (Node n : network.values()) n.update();
		partB(network);
	}

	private static long partA(Map<String, Node> network) {
		SortedSet<String> znodes = new TreeSet<>();
		for (String k : network.keySet()) {
			if (k.charAt(0) == 'z') znodes.add(k);
		}
		long out = 0;
		for (String k : znodes.reversed()) {
			out *= 2L;
			out += network.get(k).value()? 1 : 0;
		}
		return out;
	}
	private static void partB(Map<String, Node> network) {
		SortedSet<String> xnodes = new TreeSet<>();
		SortedSet<String> ynodes = new TreeSet<>();
		SortedSet<String> znodes = new TreeSet<>();
		for (String k : network.keySet()) {
			if (k.charAt(0) == 'x') xnodes.add(k);
			if (k.charAt(0) == 'y') ynodes.add(k);
			if (k.charAt(0) == 'z') znodes.add(k);
		}

		long x = 0L;
		System.out.print("  x:  ");
		for (String k : xnodes.reversed()) {
			x *= 2L;
			x += network.get(k).value()? 1L : 0L;
			System.out.print(network.get(k).value()? "1" : "0");
		}
		System.out.println();

		long y = 0L;
		System.out.print("  y:  ");
		for (String k : ynodes.reversed()) {
			y *= 2L;
			y += network.get(k).value()? 1L : 0L;
			System.out.print(network.get(k).value()? "1" : "0");
		}
		System.out.println();

		long z = 0L;
		System.out.print("  z: ");
		for (String k : znodes.reversed()) {
			z *= 2L;
			z += network.get(k).value()? 1L : 0L;
			System.out.print(network.get(k).value()? "1" : "0");
		}
		System.out.println();

		long xpy = x + y;
		String xpys = "";
		for (int i = 0; i < znodes.size(); i++) {
			xpys = (xpy%2) + xpys;
			xpy /= 2;
		}
		System.out.println("x+y: " + xpys);
		System.out.println();
	}

	/* read inputs */
	private static void readInputs(
			Scanner in,
			Map<String, ? super Input> network) {
		while (in.hasNextLine()) {
			String line = in.nextLine();
			if (line.length() == 0) return;
			Scanner toks = new Scanner(line).useDelimiter("[: ]+");
			String name = toks.next();
			boolean value = toks.nextInt() == 1;
			network.put(name, new Input(value));
		}
	}
	private static void readGates(Scanner in, Map<String, Node> network) {
		List<String> descriptions = new ArrayList<>();
		while (in.hasNextLine()) descriptions.add(in.nextLine());
		boolean changed = true;
		while (changed) {
			changed = false;
			Iterator<String> iter = descriptions.iterator();
			while (iter.hasNext()) {
				Scanner toks = new Scanner(iter.next());
				String x = toks.next();
				String op = toks.next();
				String y = toks.next();
				toks.next();
				String z = toks.next();
				if (!network.containsKey(x)) continue;
				if (!network.containsKey(y)) continue;
				changed = true;
				iter.remove();
				Node xn = network.get(x);
				Node yn = network.get(y);
				if (op.equals("AND")) {
					network.put(z, new AND(xn, yn));
				} else if (op.equals("OR")) {
					network.put(z, new OR(xn, yn));
				} else if (op.equals("XOR")) {
					network.put(z, new XOR(xn, yn));
				} else {
					System.out.println("wat");
				}
			}
		}
	}

	/* classes */
	public static interface Node {
		boolean value();
		void update();
		void swap(Node x, Node y);
	}
	private static class Input implements Node {
		private boolean v;
		public Input(boolean b) { v = b; }
		public void setValue(boolean b) { v = b; }
		@Override public boolean value() { return v; }
		@Override public void update() { ; }
		@Override public void swap(Node x, Node y) { ; }
	}
	private static class AND implements Node {
		private boolean v;
		private Node a;
		private Node b;
		public AND(Node x, Node y) {
			v = (x.value() && y.value());
			a = x;
			b = y;
		}
		@Override public boolean value() { return v; }
		@Override public void update() {
			a.update();
			b.update();
			v = (a.value() && b.value());
		}
		@Override public void swap(Node x, Node y) {
			a = (a == x)? y : (a == y)? x : a;
			b = (b == x)? y : (b == y)? x : b;
		}
	}
	private static class OR implements Node {
		private boolean v;
		private Node a;
		private Node b;
		public OR(Node x, Node y) {
			v = (x.value() || y.value());
			a = x;
			b = y;
		}
		@Override public boolean value() { return v; }
		@Override public void update() {
			a.update();
			b.update();
			v = (a.value() || b.value());
		}
		@Override public void swap(Node x, Node y) {
			a = (a == x)? y : (a == y)? x : a;
			b = (b == x)? y : (b == y)? x : b;
		}
	}
	private static class XOR implements Node {
		private boolean v;
		private Node a;
		private Node b;
		public XOR(Node x, Node y) {
			v = (x.value() != y.value());
			a = x;
			b = y;
		}
		@Override public boolean value() { return v; }
		@Override public void update() {
			a.update();
			b.update();
			v = (a.value() ^ b.value());
		}
		@Override public void swap(Node x, Node y) {
			a = (a == x)? y : (a == y)? x : a;
			b = (b == x)? y : (b == y)? x : b;
		}
	}
}
