// ignore_for_file: avoid_print, avoid_function_literals_in_foreach_calls

// Лабораторная работа №2. Знакомство с Dart.
//
// Что делает программа: по оценкам студентов группы считает средний балл,
// определяет, кому положена стипендия, и сколько денег нужно на всю группу.
//
// Где что используется:
//   классы с полями и методами - Student, Repository
//   enum                       - Scholarship
//   циклы                      - for, for-in, while
//   generics                   - Repository<T>, findBest<T>(), List<int>, Map<String, List<int>>
//   анонимные функции          - where, map, fold, expand, sort, forEach, any, every
//   Future                     - async/await, Future.delayed, .then()
//   extension                  - ScholarshipX (для enum) и GradesX (для List<int>)

/// Вид стипендии
enum Scholarship { none, regular, increased }

/// extension для enum: у каждого значения появляются название и сумма
extension ScholarshipX on Scholarship {
  String get title => switch (this) {
    Scholarship.none => 'нет',
    Scholarship.regular => 'обычная',
    Scholarship.increased => 'повышенная',
  };

  /// Условные суммы в рублях, просто для расчёта
  int get amount => switch (this) {
    Scholarship.none => 0,
    Scholarship.regular => 3500,
    Scholarship.increased => 7000,
  };
}

/// extension для списка оценок: среднее значение
extension GradesX on List<int> {
  double get average => isEmpty ? 0.0 : reduce((a, b) => a + b) / length;
}

/// Студент и его оценки за сессию
class Student {
  final String name;
  final Map<String, List<int>> grades; // предмет -> оценки

  Student(this.name, {required this.grades});

  /// Все оценки по всем предметам одним списком
  List<int> get allGrades => grades.values.expand((list) => list).toList();

  double get averageGrade => allGrades.average;

  /// Есть оценка ниже 4 - стипендии нет, все пятёрки - повышенная, иначе обычная
  Scholarship get scholarship {
    final all = allGrades;
    if (all.isEmpty || all.any((grade) => grade < 4)) {
      return Scholarship.none;
    }
    if (all.every((grade) => grade == 5)) {
      return Scholarship.increased;
    }
    return Scholarship.regular;
  }

  String info() => '$name: средний балл ${averageGrade.toStringAsFixed(2)}, '
      'стипендия: ${scholarship.title}';
}

/// Generic-класс: хранит объекты любого типа T и "загружает" их
/// асинхронно, как будто с сервера
class Repository<T> {
  final List<T> _items;
  int _failuresLeft; // сколько раз "сервер" ответит ошибкой

  Repository(this._items, {int failures = 0}) : _failuresLeft = failures;

  Future<List<T>> loadAll() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (_failuresLeft > 0) {
      _failuresLeft--;
      throw Exception('сервер не отвечает');
    }
    return List<T>.unmodifiable(_items);
  }
}

/// Загрузка с повторными попытками (цикл while)
Future<List<T>> loadWithRetry<T>(
    Repository<T> repository, {
      int maxAttempts = 3,
    }) async {
  var attempt = 1;
  while (attempt <= maxAttempts) {
    try {
      print('Попытка $attempt из $maxAttempts: загружаем журнал...');
      return await repository.loadAll();
    } on Exception catch (e) {
      print('  Ошибка: $e. Пробуем ещё раз.');
      attempt++;
    }
  }
  throw Exception('не удалось загрузить данные за $maxAttempts попытки');
}

/// Generic-функция: ищет элемент с максимальным значением score.
/// score передаём снаружи - обычно это анонимная функция
T? findBest<T>(List<T> items, double Function(T item) score) {
  T? best;
  for (final item in items) {
    if (best == null || score(item) > score(best)) {
      best = item;
    }
  }
  return best;
}

/// "Отправка" отчёта: Future, который завершится через полсекунды
Future<bool> sendReport(String report) =>
    Future.delayed(const Duration(milliseconds: 500), () => report.isNotEmpty);

Future<void> main() async {
  final repository = Repository<Student>(
    [
      Student('Иванов Иван', grades: {
        'Мобильная разработка': [5, 5, 5],
        'Базы данных': [5, 5],
        'Английский язык': [5],
      }),
      Student('Петрова Анна', grades: {
        'Мобильная разработка': [5, 4, 4],
        'Базы данных': [4, 4],
        'Английский язык': [5],
      }),
      Student('Сидоров Пётр', grades: {
        'Мобильная разработка': [3, 4, 4],
        'Базы данных': [4, 4],
        'Английский язык': [4],
      }),
      Student('Кузнецова Мария', grades: {
        'Мобильная разработка': [5, 5, 4],
        'Базы данных': [5, 5],
        'Английский язык': [5],
      }),
    ],
    failures: 1, // первая попытка "упадёт", чтобы сработал цикл while
  );

  // Future + await: ждём, пока данные "загрузятся"
  final students = await loadWithRetry(repository);
  print('Загружено студентов: ${students.length}\n');

  // Обычный for с индексом
  print('=== Ведомость ===');
  for (var i = 0; i < students.length; i++) {
    print('${i + 1}. ${students[i].info()}');
  }

  // for-in: средний балл группы по каждому предмету
  print('\n=== Средний балл по предметам ===');
  for (final subject in students.first.grades.keys) {
    final subjectGrades =
    students.expand((s) => s.grades[subject] ?? <int>[]).toList();
    print('$subject: ${subjectGrades.average.toStringAsFixed(2)}');
  }

  // Анонимные функции: фильтрация, преобразование, свёртка
  final withScholarship =
  students.where((s) => s.scholarship != Scholarship.none).toList();
  final total = withScholarship
      .map((s) => s.scholarship.amount)
      .fold(0, (sum, amount) => sum + amount);

  print('\n=== Стипендия ===');
  withScholarship.forEach((s) {
    print('${s.name}: ${s.scholarship.title}, ${s.scholarship.amount} руб.');
  });
  print('Итого на группу: $total руб. в месяц');

  // Сортировка с анонимной функцией-компаратором
  final rating = [...students]
    ..sort((a, b) => b.averageGrade.compareTo(a.averageGrade));
  print('\n=== Рейтинг ===');
  rating.forEach(
        (s) => print('${s.averageGrade.toStringAsFixed(2)}  ${s.name}'),
  );

  // Generic-функция + анонимная функция в качестве аргумента
  final best = findBest(students, (s) => s.averageGrade);
  print('\nЛучший средний балл: ${best?.name}');

  // Future через .then()
  print('\nОтправляем отчёт в деканат...');
  await sendReport('Стипендия группы: $total руб.').then((ok) {
    print(ok ? 'Отчёт отправлен' : 'Ошибка отправки');
  });
}