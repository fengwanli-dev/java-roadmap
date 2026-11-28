import java.lang.reflect.Field;
import java.util.ArrayList;

/**
 * W0 实验：ArrayList 到底什么时候扩容、扩多少
 *
 * 运行前必须加 VM 参数（JDK 9 模块化之后，反射 java.util 的内部字段要先“开门”）：
 *
 *   --add-opens java.base/java.util=ALL-UNNAMED
 *
 * IDEA：右上角 Run 配置 -> Edit Configurations -> VM options 里粘贴上面那一行
 * 命令行（在本文件所在目录执行）：
 *   javac ArrayListGrowth.java
 *   java --add-opens java.base/java.util=ALL-UNNAMED ArrayListGrowth
 *
 * 预期结论（JDK 17，Temurin）：
 *   1. new ArrayList<>() 不立刻分配数组，延迟到第一次 add 才给容量 10
 *   2. 装不下时按 oldCapacity + (oldCapacity >> 1) 扩容，也就是 1.5 倍，向下取整
 *   3. 扩容 = 申请新数组 + 复制旧元素，是 O(n) 的，所以能预估大小时直接 new ArrayList<>(size)
 *
 * 自己动手部分（别跳过，面试真的会问）：
 *   - 把第 2 段的范围改成 add 到 100，数一数一共扩容几次
 *   - 把 ensureCapacity(100) 改成 50，再看第 4 段的容量变化，想清楚为什么
 *   - LinkedList 做同样的事，对比随机访问 10000 次的耗时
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
