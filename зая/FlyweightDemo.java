import java.util.HashMap;

// Паттерн Flyweight (Приспособленец)
// Вариант №6 (Структурные паттерны)
//
// Задание: разработать приложение для создания множества объектов круга
// разного цвета. Оптимизировать память, используя паттерн Flyweight для
// повторного использования объектов с одинаковым цветом.
//
// Решение: разделим состояние объекта Circle на
//   - внутреннее (intrinsic) состояние — цвет, одинаковое для всех кругов
//     одного цвета; хранится в объекте-приспособленце CircleColor;
//   - внешнее (extrinsic) состояние — координаты (x, y) и радиус,
//     индивидуальное для каждого круга; передаётся в метод draw при вызове.

// Интерфейс приспособленца — общий для всех разделяемых объектов.
interface Shape {
    void draw(int x, int y, int radius);
}

// Конкретный приспособленец. Содержит ТОЛЬКО внутреннее состояние (цвет).
// Один объект этого класса переиспользуется многими "виртуальными" кругами.
class Circle implements Shape {
    private final String color; // внутреннее состояние

    public Circle(String color) {
        this.color = color;
        // Сообщение о создании наглядно показывает, что реальный объект
        // создаётся один раз для каждого цвета.
        System.out.println("Создание объекта Circle с цветом: " + color);
    }

    @Override
    public void draw(int x, int y, int radius) {
        // Внешнее состояние (x, y, radius) приходит параметром.
        System.out.printf("Рисую круг: цвет=%s, x=%d, y=%d, радиус=%d%n",
                color, x, y, radius);
    }
}

// Фабрика приспособленцев. Хранит уже созданные объекты и выдаёт их
// повторно вместо создания новых.
class ShapeFactory {
    // Кеш разделяемых объектов по ключу-цвету.
    private static final HashMap<String, Shape> circleMap = new HashMap<>();

    public static Shape getCircle(String color) {
        Circle circle = (Circle) circleMap.get(color);
        if (circle == null) {
            circle = new Circle(color);
            circleMap.put(color, circle);
        }
        return circle;
    }

    // Подсчёт реально созданных объектов для демонстрации экономии памяти.
    public static int getCreatedCount() {
        return circleMap.size();
    }
}

// Демонстрация работы паттерна Flyweight.
public class FlyweightDemo {
    // Случайные цвета для теста.
    private static final String[] COLORS = {
            "Красный", "Зелёный", "Синий", "Жёлтый", "Чёрный"
    };

    public static void main(String[] args) {
        System.out.println("=== Паттерн Flyweight (Приспособленец) ===");
        System.out.println("Создание 20 кругов разного цвета...\n");

        // Создаём 20 кругов: для каждого случайно выбираем цвет,
        // координаты и радиус. Благодаря фабрике для одинаковых цветов
        // будет переиспользован один и тот же объект Circle.
        for (int i = 0; i < 20; i++) {
            String color = COLORS[(int) (Math.random() * COLORS.length)];
            int x = (int) (Math.random() * 100);
            int y = (int) (Math.random() * 100);
            int radius = (int) (Math.random() * 10) + 1;

            Shape circle = ShapeFactory.getCircle(color);
            circle.draw(x, y, radius);
        }

        System.out.println();
        System.out.println("Всего создано \"виртуальных\" кругов: 20");
        System.out.println("Реально создано объектов Circle в памяти: "
                + ShapeFactory.getCreatedCount());
        System.out.println("Экономия: объекты одного цвета переиспользуются, "
                + "поэтому в памяти хранится не 20, а всего "
                + ShapeFactory.getCreatedCount() + " объекта(ов).");
    }
}
