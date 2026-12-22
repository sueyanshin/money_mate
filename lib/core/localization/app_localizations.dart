import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';

class AppStrings {
  static const Map<String, Map<String, String>> _values = {
    'en': {
      // Login
      'welcome_back': 'Welcome Back!',
      'login_subtitle': 'Manage your money with clarity, intention,\nand total peace of mind.',
      'email_address': 'Email Address',
      'email_required': 'Email address is required',
      'email_invalid': 'Please enter a valid email address',
      'password': 'Password',
      'enter_password': 'Enter your password',
      'password_required': 'Password is required',
      'password_min_length': 'Password must be at least 6 characters',
      'loading': 'Loading...',
      'login': 'Login',
      'no_account': "Don't have an account?",
      'sign_up_free': 'Sign Up Free',

      // Register
      'register': 'Register',
      'create_account': 'Create your account',
      'signup_subtitle': 'Start taking control of your finances today',
      'name_required': 'Name is required',
      'confirm_password': 'Confirm Password',
      'confirm_password_required': 'Re-enter your password',
      'passwords_not_match': 'Passwords do not match',
      'sign_up': 'Sign Up',
      'already_have_account': 'Already have an account?',

      // Bottom Nav
      'nav_home': 'Home',
      'nav_transactions': 'Transactions',
      'nav_reports': 'Reports',
      'nav_profile': 'Profile',

      // HomePage
      'greeting_morning': 'Good Morning',
      'greeting_afternoon': 'Good Afternoon',
      'greeting_evening': 'Good Evening',
      'financial_overview': 'Here is your financial overview.',
      'total_balance': 'Total Balance',
      'income_this_month': 'Income\n(This month)',
      'expense_this_month': 'Expense\n(This month)',
      'recent_transactions': 'Recent Transactions',
      'see_all': 'See All',

      // TransactionsPage
      'transactions_title': 'Transactions',
      'transactions_subtitle': 'Track where money goes',
      'total_in': 'TOTAL IN',
      'total_out': 'TOTAL OUT',
      'filter_all': 'All',
      'filter_income': 'Income',
      'filter_expense': 'Expense',
      'tap_hint': 'Tap transaction to edit or view details',
      'sorted_newest': 'Sorted by Newest',
      'today': 'TODAY',
      'yesterday': 'YESTERDAY',
      'no_transactions_in': 'No transactions in',

      // Add / Edit Transaction
      'add_transaction': 'Add Transaction',
      'edit_transaction': 'Edit Transaction',
      'expense': 'Expense',
      'income': 'Income',
      'amount': 'AMOUNT',
      'cash_outflow': 'Cash Outflow',
      'cash_inflow': 'Cash Inflow',
      'select_category': 'Select Category',
      'add_new': 'Add New',
      'title': 'Title',
      'date': 'Date',
      'note_optional': 'Note (Optional)',
      'save_transaction': 'Save Transaction',
      'update_transaction': 'Update Transaction',
      'transaction_saved': 'Transaction Saved',
      'title_required': 'Please enter transaction title',
      'saving': 'Saving...',

      // Reports
      'financial_reports': 'Financial Reports',
      'reports_subtitle': 'Understand your spending habits & monthly flow',
      'monthly': 'Monthly',
      'yearly': 'Yearly',
      'total_income': 'TOTAL INCOME',
      'total_expense': 'TOTAL EXPENSE',
      'net_savings': 'NET SAVINGS',
      'health_insight': 'HEALTH INSIGHT',
      'expense_breakdown': 'Expense Breakdown',
      'category_details': 'Category Details',
      'ranked_by_volume': 'Ranked by volume',
      'total_spent': 'TOTAL SPENT',
      'tap_segments_hint': 'Tap segments or categories to inspect',
      'no_expenses_period': 'No expenses recorded for this period',

      // Profile
      'account': 'Account',
      'identity_sync': 'Identity & Appearance',
      'personal_info': 'Personal Information',
      'update_display_name': 'Update your display name',
      'manage_categories': 'Manage Categories',
      'manage_categories_sub': 'Create, edit or delete custom categories',
      'default_currency': 'Default Currency',
      'currency_sub': 'System fixed regional currency',
      'language': 'Language',
      'language_sub': 'English / မြန်မာ',
      'appearance': 'Appearance',
      'logout': 'Logout',
      'member_since': 'Member since',
      'preferences': 'Preferences',
      'theme_and_language': 'Theme & Language',
      'theme_system': 'System',
      'theme_light': 'Light',
      'theme_dark': 'Dark',
      'theme_system_sub': 'Matches device settings',
      'theme_light_sub': 'Always light theme',
      'theme_dark_sub': 'Always dark theme',
      'full_name': 'Full Name',
      'save': 'Save',
      'profile_name_updated': 'Profile name updated successfully',
      'logout_confirm': 'Are you sure you want to log out of MoneyMate?',

      // Built-in Default Categories
      'cat_food': 'Food',
      'cat_transport': 'Transport',
      'cat_shopping': 'Shopping',
      'cat_bills': 'Bills',
      'cat_health': 'Health',
      'cat_entertainment': 'Entertainment',
      'cat_other_expense': 'Other',
      'cat_salary': 'Salary',
      'cat_freelance': 'Freelance',
      'cat_bonus': 'Bonus',
      'cat_other_income': 'Other Income',

      // category management
      'delete_category': 'Delete Category',
      'custom_categories': 'Custom Categories',
      'no_custom_categories': 'No custom categories yet',
      'no_custom_categories_sub':
          'Tap + at the top right to create your own category',
      'default_categories': 'Default Categories',
      'built_in': 'Built-in',
      'default_badge': 'Default',
      'new_category': 'New Category',
      'edit_category': 'Edit Category',
      'category_name': 'Category Name',
      'select_color': 'Select Color',
      'select_icon': 'Select Icon',
      'create_category': 'Create Category',
      'update_category': 'Update Category',

      // extra
      'category': 'Category',
      'date_and_time': 'Date & Time',
      'note': 'Note',
      'edit': 'Edit',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'delete_transaction': 'Delete Transaction',
      'delete_transaction_confirm': 'Are you sure you want to delete this transaction? This cannot be undone.',
      'transaction_deleted': 'Transaction deleted',
      'offline_banner': 'You are offline. Changes will sync automatically.',
      'empty_transactions_title': 'No transactions yet',
      'empty_transactions_sub': "You haven't recorded any expenses or income.\nTap the + button to add your first record.",
      'something_went_wrong': 'Something went wrong',
      'try_again': 'Try again',
    },
    'my': {
      // Login
      'welcome_back': 'ပြန်လည်ကြိုဆိုပါသည်!',
      'login_subtitle':
          'သင့်ငွေကြေးများကို စနစ်တကျနှင့်\nစိတ်အေးချမ်းသာစွာ စီမံခန့်ခွဲပါ။',
      'email_address': 'အီးမေးလ်လိပ်စာ',
      'email_required': 'အီးမေးလ်လိပ်စာ ထည့်သွင်းပါ',
      'email_invalid': 'မှန်ကန်သော အီးမေးလ်လိပ်စာ ထည့်သွင်းပါ',
      'password': 'စကားဝှက်',
      'enter_password': 'စကားဝှက် ထည့်သွင်းပါ',
      'password_required': 'စကားဝှက် ထည့်သွင်းပါ',
      'password_min_length': 'စကားဝှက်သည် အနည်းဆုံး ၆ လုံး ရှိရပါမည်',
      'loading': 'ခဏစောင့်ပါ...',
      'login': 'အကောင့်ဝင်မည်',
      'no_account': 'အကောင့်မရှိသေးဘူးလား?',
      'sign_up_free': 'အခမဲ့ အကောင့်ဖွင့်မည်',

      // Register
      'register': 'အကောင့်အသစ်ဖွင့်ရန်',
      'create_account': 'အကောင့်အသစ် ပြုလုပ်ပါ',
      'signup_subtitle': 'ယနေ့မှစ၍ သင့်ငွေကြေးများကို စနစ်တကျ စီမံခန့်ခွဲပါ',
      'name_required': 'အမည် ထည့်သွင်းပါ',
      'confirm_password': 'စကားဝှက် အတည်ပြုပါ',
      'confirm_password_required': 'စကားဝှက် ထပ်မံထည့်သွင်းပါ',
      'passwords_not_match': 'စကားဝှက် နှစ်ခု တူညီမှုမရှိပါ',
      'sign_up': 'အကောင့်ဖွင့်မည်',
      'already_have_account': 'အကောင့်ရှိပြီးသားလား?',

      // Bottom Nav
      'nav_home': 'ပင်မ',
      'nav_transactions': 'ငွေစာရင်း',
      'nav_reports': 'အစီရင်ခံစာ',
      'nav_profile': 'ကိုယ်ရေးအချက်အလက်',

      // HomePage
      'greeting_morning': 'မင်္ဂလာနံနက်ခင်းပါ',
      'greeting_afternoon': 'မင်္ဂလာနေ့လယ်ခင်းပါ',
      'greeting_evening': 'မင်္ဂလာညနေခင်းပါ',
      'financial_overview': 'သင့်ငွေကြေးအခြေအနေ အကျဉ်းချုပ်ဖြစ်ပါသည်။',
      'total_balance': 'စုစုပေါင်း လက်ကျန်ငွေ',
      'income_this_month': 'ဝင်ငွေ\n(ယခုလ)',
      'expense_this_month': 'အသုံးစရိတ်\n(ယခုလ)',
      'recent_transactions': 'လတ်တလော ငွေစာရင်းများ',
      'see_all': 'အားလုံးကြည့်ရန်',

      // TransactionsPage
      'transactions_title': 'ငွေစာရင်းမှတ်တမ်း',
      'transactions_subtitle': 'သင့်ငွေကြေး အဝင်အထွက်များကို စစ်ဆေးပါ',
      'total_in': 'စုစုပေါင်း ဝင်ငွေ',
      'total_out': 'စုစုပေါင်း ထွက်ငွေ',
      'filter_all': 'အားလုံး',
      'filter_income': 'ဝင်ငွေ',
      'filter_expense': 'ထွက်ငွေ',
      'tap_hint': 'ပြင်ဆင်ရန် သို့မဟုတ် အသေးစိတ်ကြည့်ရန် နှိပ်ပါ',
      'sorted_newest': 'နောက်ဆုံးရက်စွဲအလိုက်',
      'today': 'ယနေ့',
      'yesterday': 'မနေ့က',
      'no_transactions_in': 'ငွေစာရင်းမှတ်တမ်း မရှိသေးပါ —',

      // Add / Edit Transaction
      'add_transaction': 'ငွေစာရင်းအသစ်ထည့်ရန်',
      'edit_transaction': 'ငွေစာရင်းပြင်ဆင်ရန်',
      'expense': 'အသုံးစရိတ်',
      'income': 'ဝင်ငွေ',
      'amount': 'ငွေပမာဏ',
      'cash_outflow': 'ငွေထွက်',
      'cash_inflow': 'ငွေဝင်',
      'select_category': 'အမျိုးအစား ရွေးချယ်ပါ',
      'add_new': 'အသစ်ထည့်ရန်',
      'title': 'ခေါင်းစဉ်',
      'date': 'ရက်စွဲ',
      'note_optional': 'မှတ်ချက် (ထည့်လိုကထည့်ရန်)',
      'save_transaction': 'သိမ်းဆည်းမည်',
      'update_transaction': 'ပြင်ဆင်သိမ်းဆည်းမည်',
      'transaction_saved': 'ငွေစာရင်း သိမ်းဆည်းပြီးပါပြီ',
      'title_required': 'ခေါင်းစဉ် ထည့်သွင်းပါ',
      'saving': 'သိမ်းဆည်းနေပါသည်...',

      // Reports
      'financial_reports': 'ငွေကြေး အစီရင်ခံစာ',
      'reports_subtitle': 'လစဉ်နှင့် နှစ်စဉ် ငွေသုံးစွဲမှုပုံစံကို လေ့လာပါ',
      'monthly': 'လစဉ်',
      'yearly': 'နှစ်စဉ်',
      'total_income': 'စုစုပေါင်း ဝင်ငွေ',
      'total_expense': 'စုစုပေါင်း အသုံးစရိတ်',
      'net_savings': 'အသားတင် စုဆောင်းငွေ',
      'health_insight': 'ငွေကြေးသုံးသပ်ချက်',
      'expense_breakdown': 'အသုံးစရိတ် ခွဲခြမ်းစိတ်ဖြာမှု',
      'category_details': 'အမျိုးအစားအလိုက် အသေးစိတ်',
      'ranked_by_volume': 'ပမာဏအများဆုံး',
      'total_spent': 'စုစုပေါင်း သုံးစွဲငွေ',
      'tap_segments_hint':
          'အသေးစိတ်ကြည့်ရန် စက်ဝိုင်းပိုင်း သို့မဟုတ် အမျိုးအစားကို နှိပ်ပါ',
      'no_expenses_period': 'ဤကာလအတွက် အသုံးစရိတ် မှတ်တမ်းမရှိသေးပါ',

      // Profile
      'account': 'အကောင့်နှင့် အပြင်အဆင်',
      'identity_sync': 'ကိုယ်ရေးအချက်အလက်နှင့် ဘာသာစကား',
      'personal_info': 'ကိုယ်ရေးအချက်အလက်',
      'update_display_name': 'အမည် ပြောင်းလဲရန်',
      'manage_categories': 'အမျိုးအစားများ စီမံရန်',
      'manage_categories_sub':
          'ကိုယ်ပိုင်အမျိုးအစားများ ထည့်ရန်၊ ပြင်ရန်၊ ဖျက်ရန်',
      'default_currency': 'ငွေကြေးအမျိုးအစား',
      'currency_sub': 'မြန်မာကျပ် (MMK)',
      'language': 'ဘာသာစကား',
      'language_sub': 'English / မြန်မာ',
      'appearance': 'အရောင်အပြင်အဆင်',
      'logout': 'အကောင့်မှ ထွက်မည်',
      'member_since': 'အဖွဲ့ဝင်ဖြစ်သည့်လ',
      'preferences': 'အပြင်အဆင်များ',
      'theme_and_language': 'အရောင်နှင့် ဘာသာစကား',
      'theme_system': 'စက်ပစ္စည်းအတိုင်း',
      'theme_light': 'အလင်း',
      'theme_dark': 'အမှောင်',
      'theme_system_sub': 'ဖုန်း၏ ဆက်တင်အတိုင်း အလိုအလျောက်ပြောင်းမည်',
      'theme_light_sub': 'အလင်းပုံစံ အမြဲသုံးမည်',
      'theme_dark_sub': 'အမှောင်ပုံစံ အမြဲသုံးမည်',
      'full_name': 'အမည်အပြည့်အစုံ',
      'save': 'သိမ်းမည်',
      'profile_name_updated': 'အမည် ပြောင်းလဲပြီးပါပြီ',
      'logout_confirm': 'MoneyMate မှ အကောင့်ထွက်ရန် သေချာပါသလား?',

      // Built-in Default Categories
      'cat_food': 'အစားအသောက်',
      'cat_transport': 'သယ်ယူပို့ဆောင်ရေး',
      'cat_shopping': 'ဈေးဝယ်ခြင်း',
      'cat_bills': 'ဘေလ်နှင့် အင်တာနက်',
      'cat_health': 'ကျန်းမာရေး',
      'cat_entertainment': 'ဖျော်ဖြေရေး',
      'cat_other_expense': 'အခြားအသုံးစရိတ်',
      'cat_salary': 'လစာ',
      'cat_freelance': 'အချိန်ပိုင်းဝင်ငွေ',
      'cat_bonus': 'ဆုကြေးငွေ',
      'cat_other_income': 'အခြားဝင်ငွေ',

      // category management
      'delete_category': 'အမျိုးအစား ဖျက်မည်',
      'custom_categories': 'ကိုယ်ပိုင် အမျိုးအစားများ',
      'no_custom_categories': 'ကိုယ်ပိုင် အမျိုးအစား မရှိသေးပါ',
      'no_custom_categories_sub':
          'ကိုယ်ပိုင်အမျိုးအစား ဖန်တီးရန် ညာဘက်အပေါ်ထောင့်ရှိ + ကိုနှိပ်ပါ',
      'default_categories': 'မူရင်း အမျိုးအစားများ',
      'built_in': 'ပါဝင်ပြီးသား',
      'default_badge': 'မူရင်း',
      'new_category': 'အမျိုးအစားအသစ်',
      'edit_category': 'အမျိုးအစား ပြင်ဆင်ရန်',
      'category_name': 'အမျိုးအစား အမည်',
      'select_color': 'အရောင် ရွေးချယ်ပါ',
      'select_icon': 'ပုံသင်္ကေတ ရွေးချယ်ပါ',
      'create_category': 'အမျိုးအစား ဖန်တီးမည်',
      'update_category': 'အမျိုးအစား ပြင်ဆင်မည်',

      // extra
      'category': 'အမျိုးအစား',
      'date_and_time': 'ရက်စွဲနှင့် အချိန်',
      'note': 'မှတ်ချက်',
      'edit': 'ပြင်ဆင်မည်',
      'delete': 'ဖျက်မည်',
      'cancel': 'မလုပ်တော့ပါ',
      'delete_transaction': 'ငွေစာရင်း ဖျက်မည်',
      'delete_transaction_confirm':
          'ဤငွေစာရင်းကို ဖျက်ရန် သေချာပါသလား? ပြန်လည်ရယူနိုင်မည် မဟုတ်ပါ။',
      'transaction_deleted': 'ငွေစာရင်း ဖျက်ပြီးပါပြီ',
      'offline_banner': 'အင်တာနက် ပြတ်တောက်နေပါသည်။ ပြန်လည်ချိတ်ဆက်ပါက အလိုအလျောက် သိမ်းဆည်းပေးပါမည်။',
      'empty_transactions_title': 'ငွေစာရင်းမှတ်တမ်း မရှိသေးပါ',
      'empty_transactions_sub': 'ဝင်ငွေ သို့မဟုတ် အသုံးစရိတ်များ မထည့်သွင်းရသေးပါ။\nပထမဆုံးစာရင်းထည့်ရန် + ခလုတ်ကို နှိပ်ပါ။',
      'something_went_wrong': 'တစ်ခုခု မှားယွင်းနေပါသည်',
      'try_again': 'ထပ်မံကြိုးစားမည်',
    },
  };

  static String translate(String langCode, String key) {
    return _values[langCode]?[key] ?? _values['en']?[key] ?? key;
  }

  /// Translates built-in default category names while keeping custom names intact
  static String categoryName(
    String langCode, {
    required String categoryId,
    required String fallbackName,
  }) {
    final key = 'cat_$categoryId';
    return _values[langCode]?[key] ?? fallbackName;
  }
}

extension LocalizationExtension on BuildContext {
  String tr(String key, {bool listen = true}) {
    final langCode = listen
        ? watch<LocaleCubit>().state.languageCode
        : read<LocaleCubit>().state.languageCode;
    return AppStrings.translate(langCode, key);
  }

  String trCategory(
    String categoryId,
    String fallbackName, {
    bool listen = true,
  }) {
    final langCode = listen
        ? watch<LocaleCubit>().state.languageCode
        : read<LocaleCubit>().state.languageCode;
    return AppStrings.categoryName(
      langCode,
      categoryId: categoryId,
      fallbackName: fallbackName,
    );
  }
}
