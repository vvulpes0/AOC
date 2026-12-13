module StringSet = Set.Make(String)

exception Bad_input

let point_of_string string =
  match String.split_all ~sep:"," ~drop:String.is_empty string with
    | [x; y] -> (int_of_string x, int_of_string y)
    | _ -> raise Bad_input

let pois lines =
  let aux set string = 
    let ws = String.split_all ~sep:" " ~drop:String.is_empty string in
    match ws with
      | [] -> set
      | h :: t ->
        match t with
          | ["is"; "at"; p] -> set |> StringSet.add h
          | ["is"; p; "from"; x] -> set |> StringSet.add h |> StringSet.add x
          | ["is"; "between"; a; "and"; b] ->
            set |> StringSet.add h |> StringSet.add a |> StringSet.add b
          | _ -> set
  in List.fold_left aux StringSet.empty lines |> StringSet.to_list

let set_var var_count pos value =
  let aux b =
    if b > var_count then
      None
    else if b = var_count then
      Some (value, b + 1)
    else if b = pos then
      Some (1, b + 1)
    else
      Some (0, b + 1)
  in Seq.unfold aux 0 |> List.of_seq

let add_rows = List.map2 ( + )
let scale_row scale = List.map (fun x -> x*scale)
let abs a = if a < 0 then -a else a
let rec gcd a b =
  if b = 0 then a
  else (gcd[@tail_call]) b (a mod b)
let maybe_negate_row xs =
  match List.drop_while (( = ) 0) xs with
    | n :: t -> if n < 0 then scale_row (-1) xs else xs
    | _ -> xs
let reduce_row xs =
  let d = xs |> List.map abs |> List.fold_left gcd 0 in
  if d = 0 then xs
  else List.map (fun x -> x/d) xs |> maybe_negate_row

let index x list = list |> List.take_while (( <> ) x) |> List.length

let system lines =
  let ps = pois lines in
  let len = ps |> List.length in
  let loc x = index x ps in
  let rec aux f acc = function
    | [] -> acc
    | x :: xs ->
      begin
      match String.split_all ~sep:" " ~drop:String.is_empty x with
      | [] -> (aux[@tail_call]) f acc xs
      | h :: t ->
        begin
        let new_acc = match t with
          | ["is"; "at"; p] ->
            set_var len (loc h) (f @@ point_of_string p) :: acc
          | ["is"; off; "from"; a] ->
            add_rows
            (set_var len (loc h) (f @@ point_of_string off))
            (scale_row (-1) @@ set_var len (loc a) 0)
            :: acc
          | ["is"; "between"; a; "and"; b] ->
            add_rows
            (scale_row (-2) @@ set_var len (loc h) 0)
            (add_rows (set_var len (loc a) 0) (set_var len (loc b) 0))
            :: acc
          | _ -> acc
        in (aux[@tail_call]) f new_acc xs
        end
      end
  in (ps, aux fst [] lines, aux snd [] lines)

let iref matrix =
  let msize = match List.map List.length matrix with
    | [] -> 0
    | h :: t -> List.fold_left min h t
  in
  let rec aux n handled rest =
    if n >= msize then List.map reduce_row (List.rev handled @ rest)
    else
      begin
      let (occupied, vacant) =
        rest |> List.partition (fun xs -> List.nth xs n <> 0)
      in match occupied with
        | [] -> (aux[@tail_call]) (n + 1) handled rest
        | h :: t ->
          let others = t @ vacant in
          let kill xs =
            let p = List.nth h n in
            let q = List.nth xs n in
            if q = 0 then xs
            else 
              let lcm = p/(gcd p q) * q in
              let scalep = lcm / p in
              let scaleq = lcm / q in
              (add_rows (scale_row scalep h) (scale_row (-scaleq) xs))
          in (aux[@tail_call])
             (n + 1)
             (h :: List.map kill handled)
             (List.map kill others)
      end
  in aux 0 [] matrix

let input =
  stdin
  |> In_channel.input_lines

let (ps, xcoords, ycoords) =
  let (a, xss, yss) = system input in
  (a, iref xss, iref yss)

let find item =
  let n = index item ps in
  let grab vs = vs |> List.hd |> List.rev |> List.hd in
  ( xcoords |> List.filter (fun xs -> List.nth xs n <> 0) |> grab
  , ycoords |> List.filter (fun ys -> List.nth ys n <> 0) |> grab)

let part_a = find "SHOVEL"
let part_b = find "X"

let print_point (x, y) =
  print_int x;
  print_string ",";
  print_int y

let () =
  print_point part_a;
  print_string "\t";
  print_point part_b;
  print_endline ""
