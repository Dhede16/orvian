enum AppRole {
  admin,
  bendahara,
  ketuaDivisi,
  anggota,
}

class RbacService {
  static AppRole parseRole(String roleText) {
    final normalized = roleText.toLowerCase();
    if (normalized.contains('bendahara')) {
      return AppRole.bendahara;
    }
    if (normalized.contains('ketua divisi') || normalized.contains('koordinator')) {
      return AppRole.ketuaDivisi;
    }
    if (normalized.contains('admin') ||
        normalized.contains('ketua bem') ||
        normalized.contains('ketua ukm') ||
        normalized.contains('ketua pelaksana')) {
      return AppRole.admin;
    }
    return AppRole.anggota;
  }

  static String roleLabel(AppRole role) {
    switch (role) {
      case AppRole.admin:
        return 'Admin / Ketua UKM OLAHRAGA';
      case AppRole.bendahara:
        return 'Bendahara';
      case AppRole.ketuaDivisi:
        return 'Ketua Divisi';
      case AppRole.anggota:
        return 'Anggota';
    }
  }

  static bool canManageOrg(String roleText) => parseRole(roleText) == AppRole.admin;

  static bool canManageEvents(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.ketuaDivisi;
  }

  /// PRD Section 4: Hanya Bendahara yang dapat menambah atau mengubah transaksi kas.
  static bool canRecordCash(String roleText) => parseRole(roleText) == AppRole.bendahara;

  static bool canVerifyDues(String roleText) => parseRole(roleText) == AppRole.bendahara;

  /// PRD Section 2: Admin / Ketua BEM menyetujui reimburse; Bendahara mencatat & memverifikasi.
  static bool canApproveReimburse(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.bendahara;
  }

  static bool canOpenAttendance(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.ketuaDivisi;
  }

  static bool canVerifyLoanReturn(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.ketuaDivisi;
  }

  static bool canManageInventory(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.ketuaDivisi;
  }

  static bool canSendBroadcast(String roleText) {
    final role = parseRole(roleText);
    return role == AppRole.admin || role == AppRole.ketuaDivisi;
  }
}
