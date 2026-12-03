class UserProfile {
  final String id;
  final String name;
  final String nim;
  final String email;
  final String phone;
  final String role;
  final String division;
  final String photoUrl;
  final String accessLevel;

  const UserProfile({
    this.id = 'demo-user-1',
    required this.name,
    required this.nim,
    required this.email,
    this.phone = '',
    required this.role,
    required this.division,
    required this.photoUrl,
    required this.accessLevel,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? nim,
    String? email,
    String? phone,
    String? role,
    String? division,
    String? photoUrl,
    String? accessLevel,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      division: division ?? this.division,
      photoUrl: photoUrl ?? this.photoUrl,
      accessLevel: accessLevel ?? this.accessLevel,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'nim': nim,
        'email': email,
        'phone': phone,
        'role': role,
        'division': division,
        'photo_url': photoUrl,
        'access_level': accessLevel,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: (map['id'] ?? 'demo-user-1').toString(),
        name: (map['name'] ?? '').toString(),
        nim: (map['nim'] ?? '').toString(),
        email: (map['email'] ?? '').toString(),
        phone: (map['phone'] ?? '').toString(),
        role: (map['role'] ?? 'Anggota').toString(),
        division: (map['division'] ?? 'Umum').toString(),
        photoUrl: (map['photo_url'] ?? '').toString(),
        accessLevel: (map['access_level'] ?? '').toString(),
      );
}

class OrganizationInfo {
  final String id;
  final String name;
  final String period;
  final String inviteCode;
  final String campus;

  const OrganizationInfo({
    required this.id,
    required this.name,
    required this.period,
    required this.inviteCode,
    this.campus = 'Kampus Utama',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'period': period,
        'invite_code': inviteCode,
        'campus': campus,
      };

  factory OrganizationInfo.fromMap(Map<String, dynamic> map) => OrganizationInfo(
        id: map['id'].toString(),
        name: map['name'].toString(),
        period: (map['period'] ?? '2025/2026').toString(),
        inviteCode: (map['invite_code'] ?? 'UKMOLAHRAGA25').toString(),
        campus: (map['campus'] ?? 'Kampus Utama').toString(),
      );
}

class DivisionInfo {
  final String id;
  final String orgId;
  final String name;
  final String code;

  const DivisionInfo({
    required this.id,
    required this.orgId,
    required this.name,
    required this.code,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'name': name,
        'code': code,
      };

  factory DivisionInfo.fromMap(Map<String, dynamic> map) => DivisionInfo(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        name: map['name'].toString(),
        code: (map['code'] ?? '').toString(),
      );
}

class OrgMember {
  final String id;
  final String orgId;
  final String name;
  final String nim;
  final String email;
  final String phone;
  final String division;
  final String role;
  final String status;

  const OrgMember({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.name,
    this.nim = '',
    this.email = '',
    this.phone = '',
    required this.division,
    required this.role,
    this.status = 'Aktif',
  });

  OrgMember copyWith({
    String? division,
    String? role,
    String? status,
  }) {
    return OrgMember(
      id: id,
      orgId: orgId,
      name: name,
      nim: nim,
      email: email,
      phone: phone,
      division: division ?? this.division,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'name': name,
        'nim': nim,
        'email': email,
        'phone': phone,
        'division': division,
        'role': role,
        'status': status,
      };

  factory OrgMember.fromMap(Map<String, dynamic> map) => OrgMember(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        name: map['name'].toString(),
        nim: (map['nim'] ?? '').toString(),
        email: (map['email'] ?? '').toString(),
        phone: (map['phone'] ?? '').toString(),
        division: (map['division'] ?? 'Umum').toString(),
        role: (map['role'] ?? 'Anggota').toString(),
        status: (map['status'] ?? 'Aktif').toString(),
      );
}

class EventItem {
  final String id;
  final String orgId;
  final String title;
  final String description;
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
  final double satisfactionScore;

  const EventItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.title,
    this.description = '',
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
    this.satisfactionScore = 4.7,
  });

  EventItem copyWith({
    String? title,
    String? description,
    String? category,
    String? dateText,
    String? location,
    int? capacity,
    int? registered,
    int? budgetTarget,
    int? budgetRealized,
    bool? isPriority,
    String? status,
    int? readinessPercent,
    String? reminderTag,
    String? revisionTag,
  }) {
    return EventItem(
      id: id,
      orgId: orgId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dateText: dateText ?? this.dateText,
      location: location ?? this.location,
      capacity: capacity ?? this.capacity,
      registered: registered ?? this.registered,
      budgetTarget: budgetTarget ?? this.budgetTarget,
      budgetRealized: budgetRealized ?? this.budgetRealized,
      isPriority: isPriority ?? this.isPriority,
      status: status ?? this.status,
      readinessPercent: readinessPercent ?? this.readinessPercent,
      reminderTag: reminderTag ?? this.reminderTag,
      revisionTag: revisionTag ?? this.revisionTag,
      satisfactionScore: satisfactionScore,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'description': description,
        'category': category,
        'date_text': dateText,
        'location': location,
        'capacity': capacity,
        'registered': registered,
        'budget_target': budgetTarget,
        'budget_realized': budgetRealized,
        'is_priority': isPriority ? 1 : 0,
        'status': status,
        'readiness_percent': readinessPercent,
        'reminder_tag': reminderTag,
        'revision_tag': revisionTag,
        'satisfaction_score': satisfactionScore,
      };

  factory EventItem.fromMap(Map<String, dynamic> map) => EventItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        title: map['title'].toString(),
        description: (map['description'] ?? '').toString(),
        category: map['category'].toString(),
        dateText: map['date_text'].toString(),
        location: map['location'].toString(),
        capacity: (map['capacity'] as num?)?.toInt() ?? 0,
        registered: (map['registered'] as num?)?.toInt() ?? 0,
        budgetTarget: (map['budget_target'] as num?)?.toInt() ?? 0,
        budgetRealized: (map['budget_realized'] as num?)?.toInt() ?? 0,
        isPriority: map['is_priority'] == true || map['is_priority'] == 1,
        status: (map['status'] ?? 'Mendatang').toString(),
        readinessPercent: (map['readiness_percent'] as num?)?.toInt() ?? 75,
        reminderTag: map['reminder_tag']?.toString(),
        revisionTag: map['revision_tag']?.toString(),
        satisfactionScore: (map['satisfaction_score'] as num?)?.toDouble() ?? 4.7,
      );
}

class EventParticipant {
  final String id;
  final String eventId;
  final String memberName;
  final String committeeRole; // 'Ketua Panitia', 'Sekretaris', 'Logistik', 'Peserta', etc.
  final String registrationStatus; // 'Panitia' | 'Terdaftar' | 'Hadir'

  const EventParticipant({
    required this.id,
    required this.eventId,
    required this.memberName,
    required this.committeeRole,
    this.registrationStatus = 'Terdaftar',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'event_id': eventId,
        'member_name': memberName,
        'committee_role': committeeRole,
        'registration_status': registrationStatus,
      };

  factory EventParticipant.fromMap(Map<String, dynamic> map) => EventParticipant(
        id: map['id'].toString(),
        eventId: map['event_id'].toString(),
        memberName: map['member_name'].toString(),
        committeeRole: (map['committee_role'] ?? 'Peserta').toString(),
        registrationStatus: (map['registration_status'] ?? 'Terdaftar').toString(),
      );
}

class EventRundownItem {
  final String id;
  final String eventId;
  final String timeSlot;
  final String activity;
  final String pic;

  const EventRundownItem({
    required this.id,
    required this.eventId,
    required this.timeSlot,
    required this.activity,
    this.pic = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'event_id': eventId,
        'time_slot': timeSlot,
        'activity': activity,
        'pic': pic,
      };

  factory EventRundownItem.fromMap(Map<String, dynamic> map) => EventRundownItem(
        id: map['id'].toString(),
        eventId: map['event_id'].toString(),
        timeSlot: map['time_slot'].toString(),
        activity: map['activity'].toString(),
        pic: (map['pic'] ?? '').toString(),
      );
}

class TransactionItem {
  final String id;
  final String orgId;
  final String title;
  final String type; // 'in', 'out', 'dues', 'reimburse'
  final int amount;
  final String category;
  final String date;
  final String account;
  final String? eventName;
  final bool hasReceipt;
  final String? receiptPath;
  final bool isLocked;
  final String? reversalOfId;

  const TransactionItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.title,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.account,
    this.eventName,
    this.hasReceipt = true,
    this.receiptPath,
    this.isLocked = true,
    this.reversalOfId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'type': type,
        'amount': amount,
        'category': category,
        'date_text': date,
        'account_name': account,
        'event_name': eventName,
        'has_receipt': hasReceipt ? 1 : 0,
        'receipt_url': receiptPath,
        'is_locked': isLocked ? 1 : 0,
        'reversal_of_id': reversalOfId,
      };

  factory TransactionItem.fromMap(Map<String, dynamic> map) => TransactionItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        title: map['title'].toString(),
        type: map['type'].toString(),
        amount: (map['amount'] as num?)?.toInt() ?? 0,
        category: map['category'].toString(),
        date: (map['date_text'] ?? '').toString(),
        account: (map['account_name'] ?? 'Bank Mandiri').toString(),
        eventName: map['event_name']?.toString(),
        hasReceipt: map['has_receipt'] == true || map['has_receipt'] == 1,
        receiptPath: map['receipt_url']?.toString(),
        isLocked: map['is_locked'] == true || map['is_locked'] == 1,
        reversalOfId: map['reversal_of_id']?.toString(),
      );
}

class MemberDues {
  final String id;
  final String orgId;
  final String name;
  final String division;
  final String phone;
  final int unpaidMonths;
  final int amount;
  final String status; // 'Lunas', 'Menunggak', 'Verifikasi Struk'
  final String? proofFilename;

  const MemberDues({
    this.id = '',
    this.orgId = 'org-bemft-2025',
    required this.name,
    required this.division,
    this.phone = '',
    required this.unpaidMonths,
    required this.amount,
    required this.status,
    this.proofFilename,
  });

  String get effectiveId => id.isNotEmpty ? id : 'dues_${name.toLowerCase().replaceAll(' ', '_')}';

  Map<String, dynamic> toMap() => {
        'id': effectiveId,
        'org_id': orgId,
        'member_name': name,
        'division': division,
        'phone': phone,
        'unpaid_months': unpaidMonths,
        'amount': amount,
        'status': status,
        'proof_filename': proofFilename,
      };

  factory MemberDues.fromMap(Map<String, dynamic> map) => MemberDues(
        id: (map['id'] ?? '').toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        name: map['member_name'].toString(),
        division: map['division'].toString(),
        phone: (map['phone'] ?? '').toString(),
        unpaidMonths: (map['unpaid_months'] as num?)?.toInt() ?? 0,
        amount: (map['amount'] as num?)?.toInt() ?? 25000,
        status: map['status'].toString(),
        proofFilename: map['proof_filename']?.toString(),
      );
}

class ReimbursementItem {
  final String id;
  final String orgId;
  final String requesterName;
  final String title;
  final int amount;
  final String account;
  final String? eventName;
  final String? receiptPath;
  final String status; // 'Menunggu', 'Disetujui', 'Ditolak'
  final String? approvedBy;

  const ReimbursementItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.requesterName,
    required this.title,
    required this.amount,
    this.account = 'Bank Mandiri',
    this.eventName,
    this.receiptPath,
    this.status = 'Menunggu',
    this.approvedBy,
  });

  ReimbursementItem copyWith({String? status, String? approvedBy}) => ReimbursementItem(
        id: id,
        orgId: orgId,
        requesterName: requesterName,
        title: title,
        amount: amount,
        account: account,
        eventName: eventName,
        receiptPath: receiptPath,
        status: status ?? this.status,
        approvedBy: approvedBy ?? this.approvedBy,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'requester_name': requesterName,
        'title': title,
        'amount': amount,
        'account_name': account,
        'event_id': eventName,
        'receipt_url': receiptPath,
        'status': status,
        'approved_by': approvedBy,
      };

  factory ReimbursementItem.fromMap(Map<String, dynamic> map) => ReimbursementItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        requesterName: map['requester_name'].toString(),
        title: map['title'].toString(),
        amount: (map['amount'] as num?)?.toInt() ?? 0,
        account: (map['account_name'] ?? 'Bank Mandiri').toString(),
        eventName: map['event_id']?.toString(),
        receiptPath: map['receipt_url']?.toString(),
        status: (map['status'] ?? 'Menunggu').toString(),
        approvedBy: map['approved_by']?.toString(),
      );
}

class AttendanceSession {
  final String id;
  final String orgId;
  final String title;
  final String scheduleText;
  final String room;
  final String qrToken;
  final String status; // 'Sedang Berlangsung' | 'Selesai'
  final int totalMembers;

  const AttendanceSession({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.title,
    required this.scheduleText,
    required this.room,
    required this.qrToken,
    this.status = 'Sedang Berlangsung',
    this.totalMembers = 50,
  });

  AttendanceSession copyWith({String? qrToken, String? status}) => AttendanceSession(
        id: id,
        orgId: orgId,
        title: title,
        scheduleText: scheduleText,
        room: room,
        qrToken: qrToken ?? this.qrToken,
        status: status ?? this.status,
        totalMembers: totalMembers,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'schedule_text': scheduleText,
        'room': room,
        'qr_token': qrToken,
        'status': status,
        'total_members': totalMembers,
      };

  factory AttendanceSession.fromMap(Map<String, dynamic> map) => AttendanceSession(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        title: map['title'].toString(),
        scheduleText: map['schedule_text'].toString(),
        room: map['room'].toString(),
        qrToken: (map['qr_token'] ?? '').toString(),
        status: (map['status'] ?? 'Sedang Berlangsung').toString(),
        totalMembers: (map['total_members'] as num?)?.toInt() ?? 50,
      );
}

class AttendanceRecord {
  final String id;
  final String sessionId;
  final String memberName;
  final String division;
  final String time;
  final String status; // 'Hadir', 'Izin', 'Alpha'
  final String reason;

  const AttendanceRecord({
    this.id = '',
    this.sessionId = 'SES-PLENO-01',
    required this.memberName,
    required this.division,
    required this.time,
    required this.status,
    this.reason = '',
  });

  String get effectiveId =>
      id.isNotEmpty ? id : '${sessionId}__${memberName.toLowerCase().replaceAll(' ', '_')}';

  Map<String, dynamic> toMap() => {
        'id': effectiveId,
        'session_id': sessionId,
        'member_name': memberName,
        'division': division,
        'recorded_time': time,
        'status': status,
        'reason': reason,
      };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) => AttendanceRecord(
        id: (map['id'] ?? '').toString(),
        sessionId: (map['session_id'] ?? 'SES-PLENO-01').toString(),
        memberName: map['member_name'].toString(),
        division: map['division'].toString(),
        time: (map['recorded_time'] ?? '').toString(),
        status: map['status'].toString(),
        reason: (map['reason'] ?? '').toString(),
      );
}

class InventoryItem {
  final String code;
  final String orgId;
  final String name;
  final String category;
  final int totalUnits;
  final int availableUnits;
  final int borrowedUnits;
  final String condition;
  final String? borrower;
  final String? deadline;
  final String location;
  final String? photoUrl;
  final bool isLocked;

  const InventoryItem({
    required this.code,
    this.orgId = 'org-bemft-2025',
    required this.name,
    required this.category,
    required this.totalUnits,
    required this.availableUnits,
    this.borrowedUnits = 0,
    required this.condition,
    this.borrower,
    this.deadline,
    required this.location,
    this.photoUrl,
    this.isLocked = false,
  });

  InventoryItem copyWith({
    String? name,
    String? category,
    int? totalUnits,
    int? availableUnits,
    int? borrowedUnits,
    String? condition,
    String? borrower,
    String? deadline,
    String? location,
    bool? isLocked,
  }) {
    return InventoryItem(
      code: code,
      orgId: orgId,
      name: name ?? this.name,
      category: category ?? this.category,
      totalUnits: totalUnits ?? this.totalUnits,
      availableUnits: availableUnits ?? this.availableUnits,
      borrowedUnits: borrowedUnits ?? this.borrowedUnits,
      condition: condition ?? this.condition,
      borrower: borrower ?? this.borrower,
      deadline: deadline ?? this.deadline,
      location: location ?? this.location,
      photoUrl: photoUrl,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'org_id': orgId,
        'name': name,
        'category': category,
        'total_units': totalUnits,
        'available_units': availableUnits,
        'borrowed_units': borrowedUnits,
        'condition': condition,
        'location': location,
        'photo_url': photoUrl,
        'is_locked': isLocked ? 1 : 0,
      };

  factory InventoryItem.fromMap(Map<String, dynamic> map) => InventoryItem(
        code: map['code'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        name: map['name'].toString(),
        category: map['category'].toString(),
        totalUnits: (map['total_units'] as num?)?.toInt() ?? 0,
        availableUnits: (map['available_units'] as num?)?.toInt() ?? 0,
        borrowedUnits: (map['borrowed_units'] as num?)?.toInt() ?? 0,
        condition: (map['condition'] ?? 'Baik').toString(),
        location: (map['location'] ?? 'Gudang UKM OLAHRAGA').toString(),
        photoUrl: map['photo_url']?.toString(),
        isLocked: map['is_locked'] == true || map['is_locked'] == 1,
      );
}

class LoanRecord {
  final String id;
  final String orgId;
  final String itemCode;
  final String itemName;
  final String borrowerName;
  final String division;
  final String? eventName;
  final int units;
  final String borrowDate;
  final String deadline;
  final String status; // 'Dipinjam' | 'Dikembalikan' | 'Perlu ditinjau'
  final String? returnCondition;
  final String? verifiedBy;
  final String notes;

  const LoanRecord({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.itemCode,
    required this.itemName,
    required this.borrowerName,
    required this.division,
    this.eventName,
    required this.units,
    required this.borrowDate,
    required this.deadline,
    this.status = 'Dipinjam',
    this.returnCondition,
    this.verifiedBy,
    this.notes = '',
  });

  LoanRecord copyWith({
    String? status,
    String? returnCondition,
    String? verifiedBy,
    String? notes,
  }) =>
      LoanRecord(
        id: id,
        orgId: orgId,
        itemCode: itemCode,
        itemName: itemName,
        borrowerName: borrowerName,
        division: division,
        eventName: eventName,
        units: units,
        borrowDate: borrowDate,
        deadline: deadline,
        status: status ?? this.status,
        returnCondition: returnCondition ?? this.returnCondition,
        verifiedBy: verifiedBy ?? this.verifiedBy,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'item_code': itemCode,
        'item_name': itemName,
        'borrower_name': borrowerName,
        'division': division,
        'event_name': eventName,
        'units': units,
        'borrow_date': borrowDate,
        'deadline': deadline,
        'status': status,
        'return_condition': returnCondition,
        'verified_by': verifiedBy,
        'notes': notes,
      };

  factory LoanRecord.fromMap(Map<String, dynamic> map) => LoanRecord(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        itemCode: map['item_code'].toString(),
        itemName: map['item_name'].toString(),
        borrowerName: map['borrower_name'].toString(),
        division: map['division'].toString(),
        eventName: map['event_name']?.toString(),
        units: (map['units'] as num?)?.toInt() ?? 1,
        borrowDate: (map['borrow_date'] ?? '').toString(),
        deadline: (map['deadline'] ?? '').toString(),
        status: (map['status'] ?? 'Dipinjam').toString(),
        returnCondition: map['return_condition']?.toString(),
        verifiedBy: map['verified_by']?.toString(),
        notes: (map['notes'] ?? '').toString(),
      );
}

class ProposalItem {
  final String id;
  final String orgId;
  final String? eventId;
  final String docType; // 'Proposal' | 'LPJ'
  final String title;
  final int budget;
  final int stage; // 1..4
  final String status;
  final String deadline;
  final String picName;
  final String? fileUrl;
  final String notes;

  const ProposalItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    this.eventId,
    this.docType = 'Proposal',
    required this.title,
    required this.budget,
    this.stage = 1,
    required this.status,
    required this.deadline,
    required this.picName,
    this.fileUrl,
    this.notes = '',
  });

  ProposalItem copyWith({
    int? stage,
    String? status,
    String? fileUrl,
    String? notes,
  }) =>
      ProposalItem(
        id: id,
        orgId: orgId,
        eventId: eventId,
        docType: docType,
        title: title,
        budget: budget,
        stage: stage ?? this.stage,
        status: status ?? this.status,
        deadline: deadline,
        picName: picName,
        fileUrl: fileUrl ?? this.fileUrl,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'event_id': eventId,
        'doc_type': docType,
        'title': title,
        'budget': budget,
        'stage': stage,
        'status': status,
        'deadline': deadline,
        'pic_name': picName,
        'file_url': fileUrl,
        'notes': notes,
      };

  factory ProposalItem.fromMap(Map<String, dynamic> map) => ProposalItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        eventId: map['event_id']?.toString(),
        docType: (map['doc_type'] ?? 'Proposal').toString(),
        title: map['title'].toString(),
        budget: (map['budget'] as num?)?.toInt() ?? 0,
        stage: (map['stage'] as num?)?.toInt() ?? 1,
        status: (map['status'] ?? 'Draf Divisi').toString(),
        deadline: (map['deadline'] ?? '').toString(),
        picName: (map['pic_name'] ?? '').toString(),
        fileUrl: map['file_url']?.toString(),
        notes: (map['notes'] ?? '').toString(),
      );
}

class BroadcastItem {
  final String id;
  final String orgId;
  final String title;
  final String content;
  final String target;
  final String priority;
  final String senderName;
  final String sentAtText;
  final bool pushEnabled;
  final bool waEnabled;

  const BroadcastItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.title,
    required this.content,
    required this.target,
    required this.priority,
    required this.senderName,
    required this.sentAtText,
    this.pushEnabled = true,
    this.waEnabled = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'content': content,
        'target': target,
        'priority': priority,
        'sender_name': senderName,
        'sent_at': sentAtText,
        'push_enabled': pushEnabled ? 1 : 0,
        'wa_enabled': waEnabled ? 1 : 0,
      };

  factory BroadcastItem.fromMap(Map<String, dynamic> map) => BroadcastItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        title: map['title'].toString(),
        content: map['content'].toString(),
        target: map['target'].toString(),
        priority: (map['priority'] ?? 'Umum').toString(),
        senderName: (map['sender_name'] ?? 'Pengurus').toString(),
        sentAtText: (map['sent_at'] ?? 'Baru saja').toString(),
        pushEnabled: map['push_enabled'] == true || map['push_enabled'] == 1,
        waEnabled: map['wa_enabled'] == true || map['wa_enabled'] == 1,
      );
}

class ActivityLogItem {
  final String id;
  final String orgId;
  final String actorName;
  final String actorRole;
  final String action;
  final String detail;
  final String timeText;

  const ActivityLogItem({
    required this.id,
    this.orgId = 'org-bemft-2025',
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.detail,
    required this.timeText,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'org_id': orgId,
        'actor_name': actorName,
        'actor_role': actorRole,
        'action': action,
        'detail': detail,
        'created_at': timeText,
      };

  factory ActivityLogItem.fromMap(Map<String, dynamic> map) => ActivityLogItem(
        id: map['id'].toString(),
        orgId: (map['org_id'] ?? 'org-bemft-2025').toString(),
        actorName: map['actor_name'].toString(),
        actorRole: (map['actor_role'] ?? '').toString(),
        action: map['action'].toString(),
        detail: (map['detail'] ?? '').toString(),
        timeText: (map['created_at'] ?? 'Baru saja').toString(),
      );
}

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final String category; // 'rapat' | 'tenggat' | 'aset' | 'iuran' | 'broadcast'
  final String timeText;
  final bool isRead;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeText,
    this.isRead = false,
  });

  AppNotificationItem copyWith({bool? isRead}) => AppNotificationItem(
        id: id,
        title: title,
        body: body,
        category: category,
        timeText: timeText,
        isRead: isRead ?? this.isRead,
      );
}
