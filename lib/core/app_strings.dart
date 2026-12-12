import '../providers/locale_provider.dart';

class AppStrings {
  const AppStrings._();

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'home': 'Home',
      'matches': 'Matches',
      'shop': 'Shop',
      'store': 'Store',
      'membership': 'Membership',
      'account': 'Account',
      'language': 'Language',
      'appearance': 'Appearance',
      'dark': 'Dark',
      'light': 'Light',
      'system': 'System',
      'my_tickets': 'My tickets',
      'my_cart': 'My cart',
      'log_out': 'Log out',
      'free_fan': 'Free fan',
      'login_sub': 'Log in to book your seats',
      'email': 'Email address',
      'phone': 'Phone number',
      'forgot_email': "Don't remember your email? Use phone number",
      'use_email': 'Use email address instead',
      'password': 'Password',
      'log_in': 'Log in',
      'no_account': "Don't have an account?",
      'create_account': 'Create account',
      'welcome_back': 'Welcome back',
      'next_match': 'NEXT NEWROZ MATCH',
      'book_tickets': 'Book tickets',
      'book_seats': 'Book seats',
      'squad': 'Squad',
      'news': 'News',
      'fixtures': 'Newroz fixtures',
      'latest_news': 'Latest news',
      'team_shop': 'Team shop',
      'see_all': 'See all',
      'open_shop': 'Open shop',
      'home_badge': 'HOME',
      'away_badge': 'AWAY',
      'join_family': 'Join the Newroz family',
      'join_desc': 'Save on merchandise and get early access to tickets.',
      'view_plans': 'View plans',
      'manage_membership': 'Manage membership',
      'league_title': 'Iraq Stars League 2026–27',
      'all_matches': 'All matches',
      'newroz': 'Newroz',
      'matches_count': 'matches',
      'all': 'All',
      'member_sub': 'You are a free fan. Pick a plan to unlock discounts.',
      'most_popular': 'MOST POPULAR',
      'per_month': '/ month',
      'current_plan': 'Current plan',
    },
    'ku': {
      'home': '\u0633\u06D5\u0631\u06D5\u06A9\u06CC',
      'matches': '\u06CC\u0627\u0631\u06CC\u06CC\u06D5\u06A9\u0627\u0646',
      'shop': '\u0641\u0631\u06C6\u0634\u06AF\u0627',
      'store': 'ستۆر',
      'membership': '\u0626\u06D5\u0646\u062F\u0627\u0645\u06CE\u062A\u06CC',
      'account': '\u0647\u06D5\u0698\u0645\u0627\u0631',
      'language': '\u0632\u0645\u0627\u0646',
      'appearance': '\u0695\u0648\u0648\u06A9\u0627\u0631',
      'dark': '\u062A\u0627\u0631\u06CC\u06A9',
      'light': '\u0695\u0648\u0648\u0646\u0627\u06A9',
      'system': '\u0633\u06CC\u0633\u062A\u06D5\u0645',
      'my_tickets': '\u0628\u0644\u06CC\u062A\u06D5\u06A9\u0627\u0646\u0645',
      'my_cart': '\u0633\u06D5\u0628\u06D5\u062A\u06D5\u06A9\u06D5\u0645',
      'log_out':
          '\u0686\u0648\u0648\u0646\u06D5\u062F\u06D5\u0631\u06D5\u0648\u06D5',
      'free_fan':
          '\u0647\u0627\u0646\u062F\u06D5\u0631\u06CC \u0626\u0627\u0633\u0627\u06CC\u06CC',
      'login_sub':
          '\u0686\u0648\u0648\u0646\u06D5\u0698\u0648\u0648\u0631\u06D5\u0648\u06D5 \u0628\u06C6 \u06AF\u0631\u062A\u0646\u06CC \u06A9\u0648\u0631\u0633\u06CC',
      'email': '\u0626\u06CC\u0645\u06D5\u06CC\u06B5',
      'phone':
          '\u0698\u0645\u0627\u0631\u06D5\u06CC \u0645\u06C6\u0628\u0627\u06CC\u0644',
      'forgot_email':
          '\u0626\u06CC\u0645\u06D5\u06CC\u06B5\u06D5\u06A9\u06D5\u062A \u0644\u06D5\u0628\u06CC\u0631\u0686\u0648\u0648\u06D5\u061F \u0698\u0645\u0627\u0631\u06D5\u06CC \u0645\u06C6\u0628\u0627\u06CC\u0644 \u0628\u06D5\u06A9\u0627\u0631\u0628\u0647\u06CE\u0646\u06D5',
      'use_email':
          '\u0628\u06D5\u06A9\u0627\u0631\u0647\u06CE\u0646\u0627\u0646\u06CC \u0626\u06CC\u0645\u06D5\u06CC\u06B5',
      'password': '\u0648\u0634\u06D5\u06CC \u062A\u06CE\u067E\u06D5\u0695',
      'log_in':
          '\u0686\u0648\u0648\u0646\u06D5\u0698\u0648\u0648\u0631\u06D5\u0648\u06D5',
      'no_account':
          '\u0647\u06D5\u0698\u0645\u0627\u0631\u062A \u0646\u06CC\u06CC\u06D5\u061F',
      'create_account':
          '\u062F\u0631\u0648\u0633\u062A\u06A9\u0631\u062F\u0646\u06CC \u0647\u06D5\u0698\u0645\u0627\u0631',
      'welcome_back':
          '\u0628\u06D5\u062E\u06CE\u0631\u0628\u06CE\u06CC\u062A\u06D5\u0648\u06D5',
      'next_match':
          '\u06CC\u0627\u0631\u06CC \u062F\u0627\u0647\u0627\u062A\u0648\u0648\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
      'book_tickets': '\u06A9\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A',
      'book_seats':
          '\u06AF\u0631\u062A\u0646\u06CC \u06A9\u0648\u0631\u0633\u06CC',
      'squad':
          '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5\u06CC \u062A\u06CC\u067E',
      'news': '\u0647\u06D5\u0648\u0627\u06B5\u06D5\u06A9\u0627\u0646',
      'fixtures':
          '\u06CC\u0627\u0631\u06CC\u06CC\u06D5\u06A9\u0627\u0646\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
      'latest_news':
          '\u0646\u0648\u06CE\u062A\u0631\u06CC\u0646 \u0647\u06D5\u0648\u0627\u06B5\u06D5\u06A9\u0627\u0646',
      'team_shop':
          '\u0641\u0631\u06C6\u0634\u06AF\u0627\u06CC \u06CC\u0627\u0646\u06D5',
      'see_all':
          '\u0628\u06CC\u0646\u06CC\u0646\u06CC \u0647\u06D5\u0645\u0648\u0648\u06CC',
      'open_shop':
          '\u06A9\u0631\u062F\u0646\u06D5\u0648\u06D5\u06CC \u0641\u0631\u06C6\u0634\u06AF\u0627',
      'home_badge': '\u06CC\u0627\u0631\u06CC\u06AF\u0627',
      'away_badge': '\u062F\u06D5\u0631\u06D5\u0648\u06D5',
      'join_family':
          '\u0628\u0628\u06D5 \u0628\u06D5 \u0626\u06D5\u0646\u062F\u0627\u0645\u06CC \u062E\u06CE\u0632\u0627\u0646\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
      'join_desc':
          '\u062F\u0627\u0634\u06A9\u0627\u0646\u062F\u0646 \u0644\u06D5 \u0641\u0631\u06C6\u0634\u06AF\u0627 \u0648 \u06A9\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A \u067E\u06CE\u0634 \u0647\u06D5\u0645\u0648\u0648\u0627\u0646.',
      'view_plans':
          '\u0628\u06CC\u0646\u06CC\u0646\u06CC \u067E\u0644\u0627\u0646\u06D5\u06A9\u0627\u0646',
      'manage_membership':
          '\u0628\u06D5\u0695\u06CE\u0648\u06D5\u0628\u0631\u062F\u0646\u06CC \u0626\u06D5\u0646\u062F\u0627\u0645\u06CE\u062A\u06CC',
      'league_title':
          '\u062E\u0648\u0644\u06CC \u0626\u06D5\u0633\u062A\u06CE\u0631\u06D5\u06A9\u0627\u0646\u06CC \u0639\u06CE\u0631\u0627\u0642 \u0662\u0660\u0662\u0666\u2013\u0662\u0667',
      'all_matches':
          '\u0647\u06D5\u0645\u0648\u0648 \u06CC\u0627\u0631\u06CC\u06CC\u06D5\u06A9\u0627\u0646',
      'newroz': '\u0646\u06D5\u0648\u0631\u06C6\u0632',
      'matches_count': '\u06CC\u0627\u0631\u06CC',
      'all': '\u0647\u06D5\u0645\u0648\u0648',
      'member_sub':
          '\u062A\u06C6 \u0647\u0627\u0646\u062F\u06D5\u0631\u06CC \u0626\u0627\u0633\u0627\u06CC\u06CC\u062A. \u067E\u0644\u0627\u0646\u06CE\u06A9 \u0647\u06D5\u06B5\u0628\u0698\u06CE\u0631\u06D5 \u0628\u06C6 \u062F\u0627\u0634\u06A9\u0627\u0646\u062F\u0646.',
      'most_popular': '\u0628\u0627\u0648\u062A\u0631\u06CC\u0646',
      'per_month': '/ \u0645\u0627\u0646\u06AF\u0627\u0646\u06D5',
      'current_plan':
          '\u067E\u0644\u0627\u0646\u06CC \u0626\u06CE\u0633\u062A\u0627',
    },
    'ar': {
      'home': '\u0627\u0644\u0631\u0626\u064A\u0633\u064A\u0629',
      'matches': '\u0627\u0644\u0645\u0628\u0627\u0631\u064A\u0627\u062A',
      'shop': '\u0627\u0644\u0645\u062A\u062C\u0631',
      'store': 'المتجر',
      'membership': '\u0627\u0644\u0639\u0636\u0648\u064A\u0629',
      'account': '\u0627\u0644\u062D\u0633\u0627\u0628',
      'language': '\u0627\u0644\u0644\u063A\u0629',
      'appearance': '\u0627\u0644\u0645\u0638\u0647\u0631',
      'dark': '\u062F\u0627\u0643\u0646',
      'light': '\u0641\u0627\u062A\u062D',
      'system': '\u0627\u0644\u0646\u0638\u0627\u0645',
      'my_tickets': '\u062A\u0630\u0627\u0643\u0631\u064A',
      'my_cart': '\u0633\u0644\u062A\u064A',
      'log_out':
          '\u062A\u0633\u062C\u064A\u0644 \u0627\u0644\u062E\u0631\u0648\u062C',
      'free_fan': '\u0645\u0634\u062C\u0639 \u0645\u062C\u0627\u0646\u064A',
      'login_sub':
          '\u0633\u062C\u0644 \u0627\u0644\u062F\u062E\u0648\u0644 \u0644\u062D\u062C\u0632 \u0645\u0642\u0627\u0639\u062F\u0643',
      'email':
          '\u0627\u0644\u0628\u0631\u064A\u062F \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A',
      'phone': '\u0631\u0642\u0645 \u0627\u0644\u0647\u0627\u062A\u0641',
      'forgot_email':
          '\u0644\u0627 \u062A\u062A\u0630\u0643\u0631 \u0628\u0631\u064A\u062F\u0643 \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A\u061F \u0627\u0633\u062A\u062E\u062F\u0645 \u0631\u0642\u0645 \u0627\u0644\u0647\u0627\u062A\u0641',
      'use_email':
          '\u0627\u0633\u062A\u062E\u062F\u0645 \u0627\u0644\u0628\u0631\u064A\u062F \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A',
      'password':
          '\u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631',
      'log_in':
          '\u062A\u0633\u062C\u064A\u0644 \u0627\u0644\u062F\u062E\u0648\u0644',
      'no_account':
          '\u0644\u064A\u0633 \u0644\u062F\u064A\u0643 \u062D\u0633\u0627\u0628\u061F',
      'create_account':
          '\u0625\u0646\u0634\u0627\u0621 \u062D\u0633\u0627\u0628',
      'welcome_back':
          '\u0645\u0631\u062D\u0628\u0627\u064B \u0628\u0639\u0648\u062F\u062A\u0643',
      'next_match':
          '\u0645\u0628\u0627\u0631\u0627\u0629 \u0646\u0648\u0631\u0648\u0632 \u0627\u0644\u0642\u0627\u062F\u0645\u0629',
      'book_tickets':
          '\u062D\u062C\u0632 \u0627\u0644\u062A\u0630\u0627\u0643\u0631',
      'book_seats':
          '\u062D\u062C\u0632 \u0627\u0644\u0645\u0642\u0627\u0639\u062F',
      'squad': '\u0627\u0644\u0641\u0631\u064A\u0642',
      'news': '\u0627\u0644\u0623\u062E\u0628\u0627\u0631',
      'fixtures':
          '\u0645\u0628\u0627\u0631\u064A\u0627\u062A \u0646\u0648\u0631\u0648\u0632',
      'latest_news':
          '\u0622\u062E\u0631 \u0627\u0644\u0623\u062E\u0628\u0627\u0631',
      'team_shop':
          '\u0645\u062A\u062C\u0631 \u0627\u0644\u0646\u0627\u062F\u064A',
      'see_all': '\u0639\u0631\u0636 \u0627\u0644\u0643\u0644',
      'open_shop': '\u0641\u062A\u062D \u0627\u0644\u0645\u062A\u062C\u0631',
      'home_badge': '\u0623\u0631\u0636\u0646\u0627',
      'away_badge': '\u062E\u0627\u0631\u062C',
      'join_family':
          '\u0627\u0646\u0636\u0645 \u0625\u0644\u0649 \u0639\u0627\u0626\u0644\u0629 \u0646\u0648\u0631\u0648\u0632',
      'join_desc':
          '\u0648\u0641\u0631 \u0641\u064A \u0627\u0644\u0645\u062A\u062C\u0631 \u0648\u0627\u062D\u0635\u0644 \u0639\u0644\u0649 \u0623\u0648\u0644\u0648\u064A\u0629 \u062D\u062C\u0632 \u0627\u0644\u062A\u0630\u0627\u0643\u0631.',
      'view_plans': '\u0639\u0631\u0636 \u0627\u0644\u062E\u0637\u0637',
      'manage_membership':
          '\u0625\u062F\u0627\u0631\u0629 \u0627\u0644\u0639\u0636\u0648\u064A\u0629',
      'league_title':
          '\u062F\u0648\u0631\u064A \u0646\u062C\u0648\u0645 \u0627\u0644\u0639\u0631\u0627\u0642 \u0662\u0660\u0662\u0666\u2013\u0662\u0667',
      'all_matches':
          '\u062C\u0645\u064A\u0639 \u0627\u0644\u0645\u0628\u0627\u0631\u064A\u0627\u062A',
      'newroz': '\u0646\u0648\u0631\u0648\u0632',
      'matches_count': '\u0645\u0628\u0627\u0631\u0627\u0629',
      'all': '\u0627\u0644\u0643\u0644',
      'member_sub':
          '\u0623\u0646\u062A \u0645\u0634\u062C\u0639 \u0645\u062C\u0627\u0646\u064A. \u0627\u062E\u062A\u0631 \u062E\u0637\u0629 \u0644\u0644\u062D\u0635\u0648\u0644 \u0639\u0644\u0649 \u062E\u0635\u0648\u0645\u0627\u062A.',
      'most_popular':
          '\u0627\u0644\u0623\u0643\u062B\u0631 \u0634\u0639\u0628\u064A\u0629',
      'per_month': '/ \u0634\u0647\u0631\u064A\u0627\u064B',
      'current_plan':
          '\u0627\u0644\u062E\u0637\u0629 \u0627\u0644\u062D\u0627\u0644\u064A\u0629',
    },
  };
  static String of(AppLanguage lang, String key) {
    return _values[lang.code]?[key] ?? _values['en']?[key] ?? key;
  }
}
