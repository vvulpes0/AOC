module IntMap = Map.Make(Int)
module IntSet = Set.Make(Int)

let tree_positions =
  let rec aux n map = function
    | [] -> map
    | h :: t ->
      h
      |> String.to_seq
      |> Seq.mapi Pair.make
      |> Seq.filter (fun (i,c) -> c = '#')
      |> Seq.map fst
      |> IntSet.of_seq
      |> fun set -> (aux[@tail_call]) (n + 1) (map |> IntMap.add n set) t
  in IntMap.empty |> aux 0

let input =
  stdin
  |> In_channel.input_lines
  |> tree_positions

let number_of_aligned_squares map =
  let defines_square column row0 set0 (row1, set1) =
    let delta = row1 - row0 in
    let target = column + delta in
       IntSet.mem column set1
    && IntSet.mem target set0
    && IntSet.mem target set1
  in
  let rec aux count = function
    | [] -> count
    | (row,set) :: t ->
      let number_of_rooted_squares column =
        t
        |> List.filter (defines_square column row set)
        |> List.length
      in
      let new_squares =
        set
        |> IntSet.to_list
        |> List.map number_of_rooted_squares
        |> List.fold_left ( + ) 0
      in (aux[@tail_call]) (count + new_squares) t
  in map |> IntMap.bindings |> aux 0

let number_of_squares map =
  let defines_square (r0, c0) (r1, c1) =
    let delta_r = r1 - r0 in
    let delta_c = c1 - c0 in
    let grab x = function
      | Some set -> IntSet.mem x set
      | _ -> false
    in
    delta_c > 0
    && map |> IntMap.find_opt (r0 + delta_c) |> grab (c0 - delta_r)
    && map |> IntMap.find_opt (r1 + delta_c) |> grab (c1 - delta_r)
  in
  let splat (row, set) = set |> IntSet.to_list |> List.map (Pair.make row) in
  let rec aux acc = function
    | [] -> acc
    | h :: t ->
      let n = t |> List.filter (defines_square h) |> List.length in
      (aux[@tail_call]) (acc + n) t
  in
  map |> IntMap.bindings |> List.map splat |> List.flatten |> aux 0

let () =
  print_int @@ number_of_aligned_squares input;
  print_string "\t";
  print_int @@ number_of_squares input;
  print_endline ""
