import 'package:flutter/material.dart';

import '../pages/auth/create_account_page.dart';
import '../pages/auth/auth_choice_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/forgot_password_page.dart';
import '../pages/auth/security_pin_screen.dart';
import '../pages/auth/register_page.dart';
import '../pages/batches/batches_page.dart';
import '../pages/batches/batch_members_tabbed_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/drawer/data_correction_request_page.dart';
import '../pages/drawer/simple_info_page.dart';
import '../pages/member_details/member_details_page.dart';
import '../pages/members/members_page.dart';
import '../pages/search/search_page.dart';
import '../pages/tabs/excom_screen.dart';
import '../pages/excom/add_excom_member_page.dart';
import '../pages/tabs/souq_screen.dart';
import '../pages/tabs/souq_details_screen.dart';
import '../pages/tabs/services_screen.dart';
import '../pages/onboarding/onboarding_page.dart';
import '../pages/career/career_page.dart';
import '../pages/profile/add_job_vacancy_page.dart';
import '../pages/tabs/add_souq_item_page.dart';
import '../pages/drawer/forms_page.dart';
import '../pages/forms/add_form_page.dart';
import '../pages/notifications/notification_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/profile/add_privilege_page.dart';
import '../pages/profile/settings_page.dart';
import '../pages/services/add_service_page.dart';
import '../pages/admin/seed_database_page.dart';
import '../pages/events/add_event_page.dart';
import '../pages/media/add_media_page.dart';
import '../pages/tabs/media_screen.dart';
import '../pages/tabs/chat_tab_page.dart';
import '../pages/help/help_page.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.authChoice:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthChoicePage(),
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingPage(),
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginPage(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ForgotPasswordPage(),
        );
      case AppRoutes.securityPin:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SecurityPinScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterPage(),
        );
      case AppRoutes.createAccount:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CreateAccountPage(),
        );
      case AppRoutes.seedDatabase:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SeedDatabasePage(),
        );
      case AppRoutes.addService:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddServicePage(),
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const DashboardPage(),
        );
      case AppRoutes.batches:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const BatchesPage(),
        );
      case AppRoutes.batchMembers:
        final args = (settings.arguments is Map)
            ? settings.arguments as Map
            : const <String, Object?>{};
        final batchId = (args['batchId'] as String?) ?? '';
        final batchName = (args['batchName'] as String?) ?? 'Batch';
        final mainBatchKey = (args['mainBatchKey'] as String?) ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BatchMembersTabbedPage(
            selectedBatchId: batchId,
            selectedBatchName: batchName,
            selectedMainBatchKey: mainBatchKey,
          ),
        );
      case AppRoutes.members:
        final args = (settings.arguments is Map)
            ? settings.arguments as Map
            : const <String, Object?>{};
        final batchId = (args['batchId'] as String?) ?? '';
        final batchName = (args['batchName'] as String?) ?? 'Members';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MembersPage(batchId: batchId, batchName: batchName),
        );
      case AppRoutes.memberDetails:
        final args = (settings.arguments is Map)
            ? settings.arguments as Map
            : const <String, Object?>{};
        final memberId = (args['memberId'] as String?) ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MemberDetailsPage(memberId: memberId),
        );
      case AppRoutes.search:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SearchPage(),
        );
      case AppRoutes.upcomingEvents:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Upcoming Events',
            description:
                'UI placeholder. Next we will list events with poster, description, and Google Maps location link.',
          ),
        );
      case AppRoutes.addEvent:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddEventPage(),
        );
      case AppRoutes.addMedia:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddMediaPage(),
        );
      case AppRoutes.media:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MediaScreen(),
        );
      case AppRoutes.batchChat:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ChatTabPage(),
        );
      case AppRoutes.privilegeCard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Privilege Card',
            description:
                'UI placeholder. Next we will show only privilege validity status (Active/Expired) for members.',
          ),
        );
      case AppRoutes.privilegedCompanies:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Privileged Companies',
            description:
                'UI placeholder. Next we will list partner companies with logo, offer %, details, and a Google Maps link.',
          ),
        );
      case AppRoutes.gallery:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Gallery',
            description:
                'UI placeholder. Next we will show links to event photos/videos (Instagram/External).',
          ),
        );
      case AppRoutes.committeeMembers:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Committee Members',
            description:
                'UI placeholder. Next we will show committee members with tabs by year (Current, 2023-2025, etc.).',
          ),
        );
      case AppRoutes.stayConnected:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SimpleInfoPage(
            title: 'Stay Connected',
            description:
                'UI placeholder. Next we will add social media links (Facebook, Instagram).',
          ),
        );
      case AppRoutes.dataCorrectionRequest:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const DataCorrectionRequestPage(),
        );
      case AppRoutes.excom:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ExcomScreen(),
        );
      case AppRoutes.addExcomMember:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddExcomMemberPage(),
        );
      case AppRoutes.souq:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SouqScreen(),
        );
      case AppRoutes.souqDetails:
        final args = (settings.arguments is Map)
            ? settings.arguments as Map
            : const <String, Object?>{};
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SouqDetailsScreen(args: args),
        );
      case AppRoutes.addSouqItem:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddSouqItemPage(),
        );
      case AppRoutes.forms:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FormsPage(),
        );
      case AppRoutes.addForm:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddFormPage(),
        );
      case AppRoutes.services:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ServicesScreen(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfilePage(),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NotificationPage(),
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsPage(),
        );
      case AppRoutes.addPrivilege:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddPrivilegePage(),
        );
      case AppRoutes.career:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CareerPage(),
        );
      case AppRoutes.addJobVacancy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddJobVacancyPage(),
        );
      case AppRoutes.help:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HelpPage(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const DashboardPage(),
        );
    }
  }
}
