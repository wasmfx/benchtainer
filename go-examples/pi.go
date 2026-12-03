// Monte Carlo PI estimation

package main

import (
	"fmt"
	"math"
	"math/rand"
	"slices"
	"time"
)

// Parameters
const (
	PRINT_RESULTS bool = false
	NUM_TASKS          = int64(800)
	// Number of samples taken between yields.
	BATCH_SIZE = 20000
	// Number of batches to run in total. Each fiber will take YIELDS * BATCH_SIZE samples
	YIELDS = 10
)

func monte_carlo(i int64, finished chan bool) {
	inside := 0.0
	total := 0.0

	rng := rand.New(rand.NewSource(0xC0FFEE + i)) // give each thread a different rng
	for range YIELDS {
		for range BATCH_SIZE {
			x := rng.Float32()
			y := rng.Float32()

			dist := float64(x*x + y*y)

			if math.Abs(dist-1.0) < 0.0000000001 || dist < 1.0 {
				inside += 1.0
			}

			// if (i % 1000000 == 1){
			//   print(4.0 * inside/total, "\n")
			// }
			total += 1.0

		}
		if PRINT_RESULTS {
			print((4.0*inside)/total, "\n")
		}

		// This is our "yield" to allow other goroutines to run.
		time.Sleep(1 * time.Millisecond)
	}

	if PRINT_RESULTS {
		print((4.0*inside)/total, "\n")
	}

	finished <- true
}

func bench() {
	finished := make(chan bool, NUM_TASKS)
	// Spawn workers.
	for i := range NUM_TASKS {
		go monte_carlo(i, finished)
	}
	for range NUM_TASKS {
		<-finished
	}
}

func main() {
	var results []time.Duration

	runs := 11 // To match experimental methodology
	for i := 0; i < runs; i++ {
		start := time.Now()
		bench()
		result := time.Since(start)
		fmt.Println("Time: ", result)
		results = append(results, result)
		fmt.Println(".") // wasmfx version somehow corrupts data in results if we don't print something!
	}
	slices.Sort(results)
	fmt.Println("  Results: ", results)
	median := results[5]
	fmt.Println("  Median: ", median)
	//	fmt.Println("  Range: ", results[10]-results[0])
	min := results[0]
	max := results[10]
	fmt.Println("  Min-Max: ", min, max)
	p20 := results[2]
	p80 := results[8]
	fmt.Println("  p20-p80 quantile range: ", p80-p20)

	total := time.Duration(0)
	for _, x := range results {
		total += x
	}
	n := len(results)
	mean_ms := total.Milliseconds() / int64(len(results))
	fmt.Println("median,min,max,p20,p80,n,mean,language,benchmark")
	fmt.Println(median.Milliseconds(), ",", min.Milliseconds(), ",", max.Milliseconds(), ",", p20.Milliseconds(), ",", p80.Milliseconds(), ",", n, ",", mean_ms, ",go,pi")
}
