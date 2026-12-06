use aoc_2026::run;

const DAY: u32 = 4;

fn part1(input: &str) -> impl std::fmt::Display {
    input.trim().lines().map(smallest_width).sum::<usize>()
}

fn smallest_width(barcode: &str) -> usize {
    let n = barcode.len();
    (1..n).find(|&p| width_works(barcode, p)).unwrap_or(n)
}

fn width_works(barcode: &str, width: usize) -> bool {
    (0..width).all(|i| !column_clashes(barcode, i, width))
}

fn column_clashes(barcode: &str, i: usize, p: usize) -> bool {
    let mut seen = None;
    for j in (i..barcode.len()).step_by(p) {
        let c = barcode.as_bytes()[j];
        if c == b'?' {
            continue;
        }

        match seen {
            None => seen = Some(c),
            Some(s) if s != c => return true,
            Some(_) => {}
        }
    }

    false
}

fn part2(input: &str) -> impl std::fmt::Display {
    let full_input = input.trim().lines().collect::<String>();
    smallest_width(&full_input)
}

fn main() {
    run(DAY, part1, part2);
}
