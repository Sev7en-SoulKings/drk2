class JuiceItem {
  final String name;
  final String arabicName;

  const JuiceItem({
    required this.name,
    required this.arabicName,
  });
}

class JuiceList {
  static const List<JuiceItem> juices = [
    JuiceItem(name: 'Strawberry', arabicName: 'فراولة'),
    JuiceItem(name: 'Strawberry Banana', arabicName: 'فراولة بالموز'),
    JuiceItem(name: 'Lemon Mint', arabicName: 'ليمون نعناع'),
    JuiceItem(name: 'Kiwi', arabicName: 'كيوي'),
    JuiceItem(name: 'Mango', arabicName: 'مانجو'),
    JuiceItem(name: 'Papaya', arabicName: 'بابايا'),
    JuiceItem(name: 'Pomegranate', arabicName: 'رمان'),
    JuiceItem(name: 'Beet Pomegranate', arabicName: 'بنجر رمان'),
    JuiceItem(name: 'Beet', arabicName: 'بنجر'),
    JuiceItem(name: 'Prickly Pear Milk', arabicName: 'صبر بالحليب'),
    JuiceItem(name: 'Date Milk', arabicName: 'تمر بالحليب'),
    JuiceItem(name: 'Avocado', arabicName: 'أفوكادو'),
    JuiceItem(name: 'Pineapple', arabicName: 'أناناس'),
    JuiceItem(name: 'Guava', arabicName: 'جوافة'),
    JuiceItem(name: 'Guava Mint', arabicName: 'جوافة نعناع'),
    JuiceItem(name: 'Plum', arabicName: 'برقوق'),
    JuiceItem(name: 'Banana Chocolate', arabicName: 'موز شوكولاتة'),
    JuiceItem(name: 'Pistachio Sobia', arabicName: 'فستق سوبيا'),
    JuiceItem(name: 'Watermelon', arabicName: 'بطيخ'),
    JuiceItem(name: 'Apple', arabicName: 'تفاح'),
    JuiceItem(name: 'Sobia', arabicName: 'سوبيا'),
    JuiceItem(name: 'Carob', arabicName: 'خرنوب'),
    JuiceItem(name: 'Tamarind', arabicName: 'تمر هندي'),
    JuiceItem(name: 'Doum', arabicName: 'دوم'),
    JuiceItem(name: 'Roselle', arabicName: 'كركديه'),
    JuiceItem(name: 'Liquorice', arabicName: 'عرقسوس'),
    JuiceItem(name: 'Orange', arabicName: 'برتقال'),
    JuiceItem(name: 'Tangerine', arabicName: 'يوسفي'),
    JuiceItem(name: 'Orange Tangerine', arabicName: 'برتقال يوسفي'),
    JuiceItem(name: 'Carrot Orange', arabicName: 'جزر برتقال'),
    JuiceItem(name: 'Carrot Tangerine', arabicName: 'جزر يوسفي'),
    JuiceItem(name: 'Carrot', arabicName: 'جزر'),
  ];

  static JuiceItem? findByName(String name) {
    try {
      return juices.firstWhere((j) => j.name == name || j.arabicName == name);
    } catch (e) {
      return null;
    }
  }
}

