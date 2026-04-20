import '../models/chat_model.dart';
import '../models/person_model.dart';

class RechargePlan {
  final String price;
  final String validity;
  final String data;
  final String description;

  RechargePlan({
    required this.price,
    required this.validity,
    required this.data,
    required this.description,
  });
}

class AppData {
  // ================== USERS ==================
  static final List<Person> people = [
    Person(
      uid: "user_001", // ✅ Add karyu
      name: "Alice",
      avatar: "assets/images/alice.jpg",
      phone: "9876543210",
      balance: 5000,
      transactions: [
        Transaction(name: "Coffee", amount: "₹120", date: "Jan 20, 2026"),
        Transaction(name: "Mobile Recharge", amount: "₹500", date: "Jan 18, 2026"),
      ],
    ),
    Person(
      uid: "user_002", // ✅ Add karyu
      name: "Bob",
      avatar: "assets/images/bob.jpg",
      phone: "9876543211",
      balance: 3200,
      transactions: [
        Transaction(name: "Zomato", amount: "₹450", date: "Jan 19, 2026"),
        Transaction(name: "Book Store", amount: "₹800", date: "Jan 17, 2026"),
      ],
    ),
    Person(
      uid: "user_003", // ✅ Add karyu
      name: "Charlie",
      avatar: "assets/images/charlie.jpg",
      phone: "9876543212",
      balance: 7400,
      transactions: [
        Transaction(name: "Grocery Market", amount: "₹1500", date: "Jan 21, 2026"),
      ],
    ),
    Person(
      uid: "user_004", // ✅ Add karyu
      name: "David",
      avatar: "assets/images/david.jpg",
      phone: "9876543213",
      balance: 2100,
      transactions: [
        Transaction(name: "Electricity Bill", amount: "₹1200", date: "Jan 15, 2026"),
      ],
    ),
    Person(
      uid: "user_005", // ✅ Add karyu
      name: "Eva",
      avatar: "assets/images/eva.jpg",
      phone: "9876543214",
      balance: 6300,
      transactions: [
        Transaction(name: "Movie Tickets", amount: "₹600", date: "Jan 16, 2026"),
      ],
    ),
  ];

  // ================== CHAT DATA ==================
  static Map<String, List<ChatMessage>> userChats = {
    "9876543210": [],
    "9876543211": [],
    "9876543212": [],
    "9876543213": [],
    "9876543214": [],
  };

  // ================== TRANSACTION HISTORY ==================
  static final List<Transaction> history = [
    Transaction(name: "Alice", amount: "₹500", date: "Dec 24, 2025"),
    Transaction(name: "Coffee Shop", amount: "₹120", date: "Dec 23, 2025"),
    Transaction(name: "Zomato (Food)", amount: "₹450", date: "Dec 22, 2025"),
  ];

  // ================== RECHARGE PLANS ==================
  static final Map<String, List<RechargePlan>> allPlans = {
    "Jio": [
      RechargePlan(price: "299", validity: "28 Days", data: "1.5GB/Day", description: "Unlimited Calls + 100 SMS/Day"),
      RechargePlan(price: "666", validity: "84 Days", data: "1.5GB/Day", description: "Truly Unlimited + Jio Apps"),
      RechargePlan(price: "1300", validity: "8 Months", data: "2GB/Day", description: "Best Value Long Term Plan"),
    ],
    "Airtel": [
      RechargePlan(price: "265", validity: "28 Days", data: "1GB/Day", description: "Unlimited Calls"),
      RechargePlan(price: "839", validity: "84 Days", data: "2GB/Day", description: "Disney+ Hotstar Mobile"),
      RechargePlan(price: "999", validity: "84 Days", data: "2GB/Day", description: "Unlimited + Hotstar"),
    ],
    "Vi": [
      RechargePlan(price: "239", validity: "28 Days", data: "1GB/Day", description: "Unlimited Voice Calls"),
      RechargePlan(price: "666", validity: "77 Days", data: "1.5GB/Day", description: "Binge All Night"),
      RechargePlan(price: "719", validity: "84 Days", data: "1.5GB/Day", description: "Weekend Data Rollover"),
    ],
  };

  // ================== BUSINESSES ==================
  static final List<String> businesses = [
    "Coffee Shop",
    "Book Store",
    "Grocery Market",
    "Medical Store",
    "Electronics Store",
  ];

  // ================== TRENDING CATEGORIES ==================
  static final List<Map<String, dynamic>> trendingCategories = [
    {"title": "Food", "icon": "fastfood"},
    {"title": "Shopping", "icon": "shopping_bag"},
    {"title": "Travel", "icon": "flight"},
    {"title": "Movies", "icon": "movie"},
    {"title": "Bills", "icon": "receipt"},
  ];
}