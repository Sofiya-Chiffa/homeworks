import java.util.ArrayList;
import java.util.List;

// Паттерн Observer (Наблюдатель)
// Вариант №6 (Поведенческие паттерны)
//
// Задание: реализовать систему уведомлений для пользователей. Когда
// происходит событие (например, изменение состояния объекта), все
// подписчики должны получать уведомление.
//
// Решение: Subject (издатель) хранит список наблюдателей и оповещает их
// при изменении состояния. Наблюдатели (Observer) реализуют единый
// интерфейс обновления и регистрируются у издателя.

// Интерфейс наблюдателя — единый контракт для всех подписчиков.
interface Observer {
    void update(String eventName, String message);
}

// Subject (издатель) — управляет подписками и рассылает уведомления.
class Subject {
    private final List<Observer> observers = new ArrayList<>();
    private final String name;

    public Subject(String name) {
        this.name = name;
    }

    // Подписка на уведомления.
    public void attach(Observer observer) {
        observers.add(observer);
        System.out.println("  -> " + ((User) observer).getName()
                + " подписался на \"" + name + "\"");
    }

    // Отписка от уведомлений.
    public void detach(Observer observer) {
        observers.remove(observer);
        System.out.println("  -> " + ((User) observer).getName()
                + " отписался от \"" + name + "\"");
    }

    // Оповещение всех подписчиков о событии.
    public void notifyObservers(String eventName, String message) {
        System.out.println("\n[Событие на \"" + name + "\"]: " + eventName);
        for (Observer observer : observers) {
            observer.update(eventName, message);
        }
    }
}

// Конкретный наблюдатель — пользователь, получающий уведомления.
class User implements Observer {
    private final String name;

    public User(String name) {
        this.name = name;
    }

    public String getName() {
        return name;
    }

    @Override
    public void update(String eventName, String message) {
        System.out.println("  Пользователь " + name
                + " получил уведомление [" + eventName + "]: " + message);
    }
}

// Демонстрация работы паттерна Observer.
public class ObserverDemo {
    public static void main(String[] args) {
        System.out.println("=== Паттерн Observer (Наблюдатель) ===");

        // Создаём издателя — например, новостной канал.
        Subject newsChannel = new Subject("Новостной канал");

        // Создаём пользователей-подписчиков.
        User alice = new User("Алиса");
        User bob = new User("Борис");
        User carol = new User("Каролина");

        System.out.println("\n-- Подписка пользователей --");
        newsChannel.attach(alice);
        newsChannel.attach(bob);
        newsChannel.attach(carol);

        // Первое событие — получают все трое подписчиков.
        newsChannel.notifyObservers("Новости",
                "Вышло обновление Java 21!");

        // Борис отписывается — больше уведомлений не получает.
        System.out.println("\n-- Отписка Бориса --");
        newsChannel.detach(bob);

        // Второе событие — получают только оставшиеся подписчики.
        newsChannel.notifyObservers("Новости",
                "Опубликован новый стандарт по паттернам проектирования.");

        // Подписываем нового пользователя и снова рассылаем.
        System.out.println("\n-- Подписка нового пользователя --");
        User dave = new User("Давид");
        newsChannel.attach(dave);

        newsChannel.notifyObservers("Срочные новости",
                "Релиз новой версии библиотеки!");

        System.out.println("\n=== Демонстрация завершена ===");
    }
}
