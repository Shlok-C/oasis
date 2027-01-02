import oasis_dla as oasis

from concurrent.futures import ThreadPoolExecutor

import time
import csv
from pathlib import Path

OUTPUT = Path("data/timings.csv")

FIELDS = ["Algorithm", "Num Layers", "Qubit Count", "dim g", "dim su(2)", "Δ Time", "Δ Process Time"]

ALGOS = {
    "Larocca": oasis.compute_dla.compute_dla_larocca,
    "Iiyama": oasis.compute_dla.compute_dla_fast_numerical,
}

qubit_inputs = [n for n in range(1, 11)]
L = 3

done = set()
with open(OUTPUT, newline="") as f:
        done = {(str(r["Algorithm"]), int(r["Num Layers"]), int(r["Qubit Count"])) for r in csv.DictReader(f)}

def main():

    with open(OUTPUT, "a", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=FIELDS)

        if f.tell() == 0:
            writer.writeheader()
        
        for input in qubit_inputs:
            for layers in range(1, L+1):
                for algo in ["Larocca", "Iiyama"]:
                    if (algo, layers, input) in done:
                        continue

                    ansatz = oasis.Ansatz(num_qubits=input, layers=layers, rotation="ry rz")
                    generators = oasis.extract_generators(ansatz.circuit)
            
                    # DLA, time delta, process time delta
                    dla, dt, dpt = timeit(ALGOS[algo], generators)

                    writer.writerow({
                        "Algorithm": algo,
                        "Num Layers": layers,
                        "Qubit Count": input,
                        "dim g": len(dla),
                        "dim su(2)": 4**(input) - 1,
                        "Δ Time": dt,
                        "Δ Process Time": dpt
                    })

                f.flush()


def timeit(func: function, arg) -> tuple[list, float, float]:

    t1 = time.perf_counter()
    p1 = time.process_time()
    output = func(arg)
    dt = time.perf_counter() - t1
    dpt = time.process_time() - p1

    print(f"{func.__name__} ran for {dt} seconds")

    return output, dt, dpt
         
def single_threaded(generators):
    
    t1 = time.perf_counter()
    _ = oasis.compute_dla.compute_dla_larocca(generators)
    t2 = time.perf_counter()
    t_l = t2 - t1

    t1 = time.perf_counter()
    _ = oasis.compute_dla.compute_dla_fast_numerical(generators)
    t2 = time.perf_counter()
    t_i = t2 - t1

    return t_l, t_i


def multi_threaded(generators):

    t1 = time.perf_counter()
    with ThreadPoolExecutor(max_workers=2) as pool:
            a = pool.submit(oasis.compute_dla.compute_dla_larocca, generators)
            b = pool.submit(oasis.compute_dla.compute_dla_fast_numerical, generators)
    
            result_a, result_b = a.result(), b.result()
    t2 = time.perf_counter()

    return t2 - t1

    

if __name__ == "__main__":
    main()
