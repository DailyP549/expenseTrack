/// Feature module descriptor for clean feature-first organization.
enum FeatureModule {
  dashboard('Dashboard', 'Weekly overview and daily allowance summary'),
  expenses('Expenses', 'Expense entries, editing, search, and filters'),
  categories('Categories', 'Custom and built-in expense categories'),
  budgets('Budgets', 'Weekly & daily spending limits, alerts, and history'),
  analytics('Analytics', 'Interactive charts and spending insights'),
  recurring('Recurring', 'Automated recurring expense rules'),
  settings('Settings', 'Theme, notifications, CSV export, and JSON backup');

  const FeatureModule(this.label, this.description);

  final String label;
  final String description;
}
