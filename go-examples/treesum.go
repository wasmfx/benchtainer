package main

import (
	"fmt"
	"os"
	"slices"
	"strconv"
	"time"
)

type tree struct {
	val         int32
	left, right *tree
}

func makeTree(height int32, leafVal int32) tree {
	if height == 0 {
		return tree{leafVal, nil, nil}
	} else {
		children := makeTree(height-1, leafVal)
		return tree{0, &children, &children}
	}
}

// Traverse the tree and send all the leaf values on the channel.
func generator(c chan int32, t tree, arg0 int32, arg1 int32, arg2 int32) {
	if t.val != 0 {
		c <- t.val + arg0 + arg1 + arg2
	} else {
		if t.left != nil {
			generator(c, *t.left, arg0, arg1, arg2)
		}
		if t.right != nil {
			generator(c, *t.right, arg1, arg2, arg0)
		}
	}
}

func runGenerator(c chan int32, t tree) {
	generator(c, t, 0, 1, 2)
	close(c)
}

// Sum up the numbers sent on the given channel.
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
	t := makeTree(n, 1)
	result := int32(0)
	for i := 0; i < (1 << (24 - n)); i++ {
		c := make(chan int32)
		go runGenerator(c, t)
		result = summer(c)
	}
	fmt.Println("Result: ", result)
}

func main() {
	arg, err := strconv.Atoi(os.Args[1])
	if err != nil {
		panic("arg not parsed as int32")
	}
	if arg > 24 {
		panic("arg too large! (max 24 for go)")
	}

	var results []time.Duration

	size := int32(arg)

	runs := 11 // To match experimental methodology
	for i := 0; i < runs; i++ {
		start := time.Now()
		runsum(size)
		fmt.Println("Benchmark size: ", size)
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
	fmt.Println(median.Milliseconds(), ",", min.Milliseconds(), ",", max.Milliseconds(), ",", p20.Milliseconds(), ",", p80.Milliseconds(), ",", n, ",", mean_ms, ",go,treesum")
}

// ok:wq
