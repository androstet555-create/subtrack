// دورات الدفع
enum BillingCycle { weekly, monthly, yearly, oneTime }

class AppSubscription {
  final String id;
  final String name;
  final String?
      packageName; // اسم حزمة التطبيق (بيكون Null لو اشتراك خارجي زي الجيم)
  final double cost; // التكلفة
  final String currency; // العملة (EGP, USD, etc.)
  final BillingCycle cycle; // شهري ولا سنوي
  final String category; // التصنيف (ترفيه، صحة، عمل، الخ)
  final DateTime nextPaymentDate; // ميعاد الدفع الجاي
  final int reminderDays; // يفكرك قبلها بكام يوم (مثلا 3 أيام)
  final bool isExternal; // هل ده اشتراك خارجي (True) ولا تطبيق موبايل (False)؟
  final bool isPaused; // هل الاشتراك متجمد؟
  final DateTime? lastUsed; // آخر مرة فتحت التطبيق (عشان نحسب الفلوس المهدرة)

  AppSubscription({
    required this.id,
    required this.name,
    this.packageName,
    required this.cost,
    required this.currency,
    required this.cycle,
    required this.category,
    required this.nextPaymentDate,
    required this.reminderDays,
    required this.isExternal,
    required this.isPaused,
    this.lastUsed,
  });

  // دالة صغيرة عشان لو حبينا نعدل حاجة في الاشتراك (زي تجميده مثلاً)
  AppSubscription copyWith({
    String? id,
    String? name,
    String? packageName,
    double? cost,
    String? currency,
    BillingCycle? cycle,
    String? category,
    DateTime? nextPaymentDate,
    int? reminderDays,
    bool? isExternal,
    bool? isPaused,
    DateTime? lastUsed,
  }) {
    return AppSubscription(
      id: id ?? this.id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      cost: cost ?? this.cost,
      currency: currency ?? this.currency,
      cycle: cycle ?? this.cycle,
      category: category ?? this.category,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      reminderDays: reminderDays ?? this.reminderDays,
      isExternal: isExternal ?? this.isExternal,
      isPaused: isPaused ?? this.isPaused,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}
