package main

import (
	"fmt"
	"os"
	"slices"
	"strconv"
	"time"
)

// Generate some numbers. (As it happens, the ones from 0..n.)
// Send them on the given channel.
func generator(c chan int32, n int32) {
	for i := int32(0); i < n; i++ {
		c <- i
	}
	close(c)
}

// Sum up the numbers sent on the given channcel.
func summer(c chan int32) int32 {
	result := int32(0)
	for {
		p, more := <-c
		if !more {
			break
		}
		result += p
	}
	return result
}

func runsum(n int32) {
	c := make(chan int32)
	go generator(c, n)
	result := summer(c)
	fmt.Println("Result: ", result)
}

func main() {
	first, err := strconv.Atoi(os.Args[1])
	if err != nil {
		panic("arg not parsed as int32")
	}

	var results []time.Duration

	runs := 11 // To match experimental methodology
	for i := 0; i < runs; i++ {
		start := time.Now()
		runsum(int32(first))
		fmt.Println("Benchmark size: ", first)
		result := time.Since(start)
		fmt.Println("Time: ", result)
		results = append(results, result)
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
	fmt.Println(median.Milliseconds(), ",", min.Milliseconds(), ",", max.Milliseconds(), ",", p20.Milliseconds(), ",", p80.Milliseconds(), ",", n, ",", mean_ms, ",go,itersum")
}

// ok:wq
