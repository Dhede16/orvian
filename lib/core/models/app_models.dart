class UserProfile {
  final String name;
  final String nim;
  final String email;
  final String role;
  final String division;
  final String photoUrl;
  final String accessLevel;

  const UserProfile({
    required this.name,
    required this.nim,
    required this.email,
    required this.role,
    required this.division,
    required this.photoUrl,
    required this.accessLevel,
  });
}

class EventItem {
  final String id;
  final String title;
  final String category;
  final String dateText;
  final String location;
  final int capacity;
  final int registered;
  final int budgetTarget;
  final int budgetRealized;
  final bool isPriority;
  final String status; // 'Mendatang', 'Berlangsung', 'Selesai'
  final int readinessPercent;
  final String? reminderTag;
  final String? revisionTag;

  const EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.dateText,
    required this.location,
    required this.capacity,
    required this.registered,
    required this.budgetTarget,
    required this.budgetRealized,
    required this.isPriority,
    required this.status,
    this.readinessPercent = 78,
    this.reminderTag,
    this.revisionTag,
  });
}

class TransactionItem {
  final String id;
  final String title;
  final String type; // 'in', 'out', 'dues', 'reimburse'
  final int amount;
  final String category;
  final String date;
  final String account;
  final String? eventName;
  final bool hasReceipt;

  const TransactionItem({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.account,
    this.eventName,
    this.hasReceipt = true,
  });
}

class MemberDues {
  final String name;
  final String division;
  final int unpaidMonths;
  final int amount;
  final String status; // 'Lunas', 'Menunggak', 'Verifikasi Struk'
  final String? proofFilename;

  const MemberDues({
    required this.name,
    required this.division,
    required this.unpaidMonths,
    required this.amount,
    required this.status,
    this.proofFilename,
  });
}

class AttendanceRecord {
  final String memberName;
  final String division;
  final String time;
  final String status; // 'Hadir', 'Izin', 'Alpha'

  const AttendanceRecord({
    required this.memberName,
    required this.division,
    required this.time,
    required this.status,
  });
}

class InventoryItem {
  final String code;
  final String name;
  final String category;
  final int totalUnits;
  final int availableUnits;
  final int borrowedUnits;
  final String condition;
  final String? borrower;
  final String? deadline;
  final String location;
  final bool isLocked;

  const InventoryItem({
    required this.code,
    required this.name,
    required this.category,
    required this.totalUnits,
    required this.availableUnits,
    this.borrowedUnits = 0,
    required this.condition,
    this.borrower,
    this.deadline,
    required this.location,
    this.isLocked = false,
  });
}

