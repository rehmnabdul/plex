class GalleryEmployee {
  const GalleryEmployee({
    required this.id,
    required this.first,
    required this.last,
    required this.role,
    required this.grade,
    required this.status,
    required this.delta,
    required this.company,
  });

  final int id;
  final String first;
  final String last;
  final String role;
  final int grade;
  final String status;
  final int delta;
  final String company;

  String get fullName => '$first $last';
}

class GalleryOrder {
  const GalleryOrder({
    required this.id,
    required this.customer,
    required this.total,
    required this.status,
  });

  final String id;
  final String customer;
  final double total;
  final String status;
}

const List<String> galleryCountries = <String>[
  'Pakistan',
  'India',
  'United Kingdom',
  'Germany',
  'Italy',
  'China',
  'Sri Lanka',
  'Bangladesh',
  'Australia',
  'United States',
  'United Arab Emirates',
  'Saudi Arabia',
  'Egypt',
  'Canada',
  'France',
];

const List<String> galleryRoles = <String>[
  'Engineer',
  'Manager',
  'Designer',
  'Analyst',
];

const List<String> galleryStatuses = <String>['Active', 'On leave', 'Contract'];

final List<GalleryEmployee> galleryEmployees = List<GalleryEmployee>.generate(
  40,
  (int i) => GalleryEmployee(
    id: i + 1,
    first: <String>[
      'Amina',
      'Omar',
      'Sara',
      'Hassan',
      'Layla',
      'Noah',
      'Maya',
      'Zain',
    ][i % 8],
    last: <String>[
      'Khan',
      'Malik',
      'Ahmed',
      'Shah',
      'Raza',
      'Iqbal',
      'Farooq',
      'Siddiqui',
    ][i % 8],
    role: galleryRoles[i % galleryRoles.length],
    grade: 10 + (i % 8),
    status: galleryStatuses[i % galleryStatuses.length],
    delta: (i % 7) - 3,
    company: i.isEven ? 'Northwind Labs' : 'Cedar Analytics',
  ),
);

final List<GalleryOrder> galleryOrders = List<GalleryOrder>.generate(
  24,
  (int i) => GalleryOrder(
    id: 'ORD-${1000 + i}',
    customer: galleryEmployees[i % galleryEmployees.length].fullName,
    total: 120 + (i * 17.5),
    status: <String>['Open', 'Packed', 'Shipped', 'Closed'][i % 4],
  ),
);
