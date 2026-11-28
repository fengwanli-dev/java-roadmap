package w0_basics;

import java.lang.reflect.Field;
import java.util.ArrayList;

/**
 * W0 实验：ArrayList 到底什么时候扩容、扩多少
 *
 * 需要 VM 参数（JDK 9 之后反射 java.util 的内部字段要先"开门"）：
 *   --add-opens java.base/java.util=ALL-UNNAMED
 *
 * IDEA：运行配置已保存为「ArrayListGrowth (add-opens)」，选它直接运行
 * 命令行（在项目根目录 E:\java-roadmap 执行）：
 *   javac -encoding UTF-8 -d out\production\java-roadmap w0_basics\ArrayListGrowth.java
 *   java --add-opens java.base/java.util=ALL-UNNAMED -cp out\production\java-roadmap w0_basics.ArrayListGrowth
 *
 * 结论（JDK 17）：
 *   1. new ArrayList<>() 不立刻分配数组，第一次 add 才给容量 10
 *   2. 装不下时扩成 old + (old >> 1)，即 1.5 倍向下取整：10 → 15 → 22 → 33 → 49 → 73
 *   3. 扩容 = 新建数组 + 复制旧元素，O(n)，能预估大小时用 new ArrayList<>(size)
 */
public class ArrayListGrowth {

    /** 反射读出 elementData 数组的真实长度；读不到（没加 --add-opens）返回 -1 */
    private static int capacityOf(ArrayList<?> list) {
        try {
            Field field = ArrayList.class.getDeclaredField("elementData");
            field.setAccessible(true);
            return ((Object[]) field.get(list)).length;
        } catch (ReflectiveOperationException | RuntimeException e) {
            return -1;
        }
    }

    /** 从 from 加到 to，只在容量发生变化的时刻打印一行 */
    private static void addAndReport(ArrayList<Integer> list, int from, int to) {
        int last = capacityOf(list);
        for (int i = from; i <= to; i++) {
            list.add(i);
            int cap = capacityOf(list);
            if (cap != last) {
                System.out.printf("  add(%-3d)  size=%-3d  capacity=%-3d  <== 扩容%n", i, list.size(), cap);
                last = cap;
            }
        }
    }

    public static void main(String[] args) {
        System.out.println("JDK        : " + System.getProperty("java.version"));
        System.out.println("VM         : " + System.getProperty("java.vm.name"));

        if (capacityOf(new ArrayList<>()) < 0) {
            System.out.println();
            System.out.println("[读不到容量] 反射被模块系统挡住了，请在 VM options 里加上：");
            System.out.println("  --add-opens java.base/java.util=ALL-UNNAMED");
            return;
        }

        System.out.println();
        System.out.println("== 1. new ArrayList<>() 刚创建 ==");
        ArrayList<Integer> lazy = new ArrayList<>();
        System.out.printf("  size=%d  capacity=%d   （0 表示还没分配数组）%n", lazy.size(), capacityOf(lazy));

        System.out.println();
        System.out.println("== 2. 连续 add(1..50) ==");
        addAndReport(lazy, 1, 50);

        System.out.println();
        System.out.println("== 3. new ArrayList<>(30) 连续 add(1..40) ==");
        ArrayList<Integer> fixed = new ArrayList<>(30);
        System.out.printf("  刚创建 capacity=%d%n", capacityOf(fixed));
        addAndReport(fixed, 1, 40);

        System.out.println();
        System.out.println("== 4. ensureCapacity(100) 一次到位，再 add(1..100) ==");
        ArrayList<Integer> planned = new ArrayList<>();
        planned.ensureCapacity(100);
        System.out.printf("  ensureCapacity(100) 之后 capacity=%d%n", capacityOf(planned));
        addAndReport(planned, 1, 100);
        System.out.println("  全程没有再扩容：容量是提前要来的，不是长出来的");

        System.out.println();
        System.out.println("== 结论 ==");
        System.out.println("  初始容量 10；每次不够用时变成 1.5 倍（向下取整）；扩容要复制整个数组。");
    }
}