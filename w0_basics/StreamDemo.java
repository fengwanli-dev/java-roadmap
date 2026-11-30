package w0_basics;

import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

public class StreamDemo {

    public static void main(String[] args) {
        List<Integer> numbers = Arrays.asList(1,2,3,4,5,6,7,8,9,10,
                11,12,13,14,15,16,17,18,19,20);
        List<String> names = Arrays.asList("  Tom ", "jerry", " ALICE", "bob  ");

        System.out.println("1) 偶数:  " + evenNumbers(numbers));
        System.out.println("2) 大写:  " + upperNames(names));
        System.out.println("3) 分组:  " + groupByEven(numbers));
        System.out.println("4) 前3大: " + top3(numbers));
    }

    // 1. 过滤出偶数，返回 List<Integer>
    static List<Integer> evenNumbers(List<Integer> list) {
        return list.stream()
                .filter(n -> n % 2 == 0)
                .collect(Collectors.toList());
    }

    // 2. 去掉首尾空格 + 转大写，返回 List<String>
    static List<String> upperNames(List<String> list) {
        return list.stream()
                .map(String::trim)
                .map(String::toUpperCase)
                .collect(Collectors.toList());
    }

    // 3. 按奇偶分成两组，返回 Map<Boolean, List<Integer>>
    static Map<Boolean, List<Integer>> groupByEven(List<Integer> list) {
        return list.stream()
                .collect(Collectors.groupingBy(n -> n % 2 == 0));
    }

    // 4. 从大到小排序，取前 3 个
    static List<Integer> top3(List<Integer> list) {
        return list.stream()
                .sorted(Comparator.reverseOrder())
                .limit(3)
                .collect(Collectors.toList());
    }
}