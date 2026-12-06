use aoc_2026::run;

const DAY: u32 = 3;

fn part1(input: &str) -> impl std::fmt::Display {
    //     let input = r#"#.#.#
    // .....
    // #.#.#
    // .....
    // #.#.#"#;

    let grid: Vec<&[u8]> = input.trim().lines().map(str::as_bytes).collect();
    let h = grid.len();
    let w = grid[0].len();

    let tree_cols: Vec<Vec<usize>> = grid
        .iter()
        .map(|row| {
            row.iter()
                .enumerate()
                .filter(|(_, &b)| b == b'#')
                .map(|(c, _)| c)
                .collect()
        })
        .collect();

    let mut count = 0;
    for r in 0..h {
        let row_trees: &[usize] = &tree_cols[r];
        for i in 0..row_trees.len() {
            for j in (i + 1)..row_trees.len() {
                let c1 = row_trees[i];
                let c2 = row_trees[j];
                let s = c2 - c1;
                if r + s >= h {
                    break;
                }

                if grid[r + s][c1] == b'#' && grid[r + s][c2] == b'#' {
                    count += 1;
                }
            }
        }
    }

    format!("Count: {}", count)
}

fn is_tree(grid: &Vec<&[u8]>, t: (i64, i64)) -> bool {
    let h = grid.len();
    let w = grid[0].len();
    let r = t.0;
    let c = t.1;
    if r < 0 || r >= h as i64 || c < 0 || c >= w as i64 {
        return false;
    }

    grid[r as usize][c as usize] == b'#'
}

fn part2(input: &str) -> impl std::fmt::Display {
    let grid: Vec<&[u8]> = input.trim().lines().map(str::as_bytes).collect();
    let h = grid.len();
    let w = grid[0].len();

    let trees: Vec<(i64, i64)> = grid
        .iter()
        .enumerate()
        .flat_map(|(r, row)| {
            row.iter()
                .enumerate()
                .filter(|(_, &b)| b == b'#')
                .map(move |(c, _)| (r as i64, c as i64))
        })
        .collect();

    let mut count = 0;
    for i in 0..trees.len() {
        for j in (i + 1)..trees.len() {
            let (r1, c1) = trees[i];
            let (r2, c2) = trees[j];
            let (dr, dc) = (r2 - r1, c2 - c1);

            for (pr, pc) in [(dc, -dr), (-dc, dr)] {
                let c = (r2 + pr, c2 + pc);
                let d = (r1 + pr, c1 + pc);
                if is_tree(&grid, c) && is_tree(&grid, d) {
                    count += 1;
                }
            }
        }
    }

    format!("Count: {}", count / 4)
}

fn main() {
    run(DAY, part1, part2);
}
