import 'package:flutter/material.dart';

import 'account_delete_success_screen.dart';
import 'account_settings_screen.dart';
import 'advanced_search_screen.dart';
import 'applied_job_details_screen.dart';
import 'application_status_screen.dart';
import 'application_timeline_screen.dart';
import 'applications_screen.dart';
import 'archived_messages_screen.dart';
import 'blog_screen.dart';
import 'certifications_screen.dart';
import 'companies_list_screen.dart';
import 'company_about_screen.dart';
import 'company_culture_screen.dart';
import 'company_followers_screen.dart';
import 'company_jobs_screen.dart';
import 'company_locations_screen.dart';
import 'company_news_screen.dart';
import 'company_profile_screen.dart';
import 'company_reviews_screen.dart';
import 'company_team_members_screen.dart';
import 'create_saved_search_screen.dart';
import 'cv_templates_screen.dart';
import 'edit_bio_screen.dart';
import 'edit_profile_screen.dart';
import 'error_screen.dart';
import 'expired_jobs_screen.dart';
import 'feedback_screen.dart';
import 'filter_jobs_screen.dart';
import 'forgot_password_screen.dart';
import 'global_search_screen.dart';
import 'group_chat_screen.dart';
import 'help_center_screen.dart';
import 'interview_scheduling_screen.dart';
import 'job_detail_screen.dart';
import 'job_comparison_screen.dart';
import 'job_model.dart';
import 'job_preferences_screen.dart';
import 'job_requirements_checklist_screen.dart';
import 'jobs_by_category_screen.dart';
import 'languages_screen.dart';
import 'loading_skeleton_screen.dart';
import 'login_screen.dart';
import 'message_search_screen.dart';
import 'message_thread_screen.dart';
import 'network_error_screen.dart';
import 'notification_history_screen.dart';
import 'notification_screen.dart';
import 'onboarding_screen.dart';
import 'onboarding_tour_screen.dart';
import 'main_wrapper.dart';
import 'payment_methods_screen.dart';
import 'pinned_messages_screen.dart';
import 'portfolio_management_screen.dart';
import 'portfolio_screen.dart';
import 'premium_screen.dart';
import 'privacy_and_data_screen.dart';
import 'privacy_policy_screen.dart';
import 'profile_setup_screen.dart';
import 'profile_setup_summary_screen.dart';
import 'public_profile_screen.dart';
import 'recommended_jobs_screen.dart';
import 'referral_program_screen.dart';
import 'register_screen.dart';
import 'reset_password_screen.dart';
import 'resume_screen.dart';
import 'saved_searches_screen.dart';
import 'search_history_screen.dart';
import 'search_results_screen.dart';
import 'security_settings_screen.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'terms_of_service_screen.dart';
import 'trending_jobs_screen.dart';
import 'two_factor_auth_screen.dart';
import 'verification_email_screen.dart';
import 'video_call_screen.dart';
import 'voice_call_screen.dart';
import 'welcome_screen.dart';
import 'withdraw_application_screen.dart';
import 'work_profile_setup_screen.dart';
import 'work_detail_forms_screen.dart';
import 'screen_catalog_screen.dart';
import 'auth_guard.dart';

class AppRoutes {
  static const String mainWrapper = '/main-wrapper';
  static const String screenCatalog = '/screens';
  static const String home = '/home';
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String onboarding = '/onboarding';
  static const String onboardingTour = '/onboarding-tour';
  static const String profileSetup = '/profile-setup';
  static const String profileSetupSummary = '/profile-setup-summary';
  static const String applications = '/applications';
  static const String jobDetail = '/job-detail';
  static const String jobComparison = '/job-comparison';
  static const String jobCategory = '/jobs-by-category';
  static const String searchResults = '/search-results';
  static const String globalSearch = '/global-search';
  static const String advancedSearch = '/advanced-search';
  static const String savedSearches = '/saved-searches';
  static const String createSavedSearch = '/create-saved-search';
  static const String searchHistory = '/search-history';
  static const String filterJobs = '/filter-jobs';
  static const String trendingJobs = '/trending-jobs';
  static const String recommendedJobs = '/recommended-jobs';
  static const String expiredJobs = '/expired-jobs';
  static const String companiesList = '/companies-list';
  static const String companyProfile = '/company-profile';
  static const String companyJobs = '/company-jobs';
  static const String companyAbout = '/company-about';
  static const String companyReviews = '/company-reviews';
  static const String companyFollowers = '/company-followers';
  static const String companyTeam = '/company-team';
  static const String companyLocations = '/company-locations';
  static const String companyNews = '/company-news';
  static const String companyCulture = '/company-culture';
  static const String resume = '/resume';
  static const String certifications = '/certifications';
  static const String languages = '/languages';
  static const String jobPreferences = '/job-preferences';
  static const String applicationStatus = '/application-status';
  static const String applicationTimeline = '/application-timeline';
  static const String appliedJobDetails = '/applied-job-details';
  static const String withdrawApplication = '/withdraw-application';
  static const String jobRequirements = '/job-requirements';
  static const String messageThread = '/message-thread';
  static const String messageSearch = '/message-search';
  static const String archivedMessages = '/archived-messages';
  static const String pinnedMessages = '/pinned-messages';
  static const String groupChat = '/group-chat';
  static const String voiceCall = '/voice-call';
  static const String videoCall = '/video-call';
  static const String notificationHistory = '/notification-history';
  static const String accountSettings = '/account-settings';
  static const String privacyAndData = '/privacy-and-data';
  static const String paymentMethods = '/payment-methods';
  static const String premium = '/premium';
  static const String helpCenter = '/help-center';
  static const String twoFactorAuth = '/two-factor-auth';
  static const String verificationEmail = '/verification-email';
  static const String accountDeleteSuccess = '/account-delete-success';
  static const String publicProfile = '/public-profile';
  static const String blog = '/blog';
  static const String cvTemplates = '/cv-templates';
  static const String referralProgram = '/referral-program';
  static const String feedback = '/feedback';
  static const String error = '/error';
  static const String loadingSkeleton = '/loading-skeleton';
  static const String networkError = '/network-error';
  static const String privacyPolicy = '/privacy-policy';
  static const String terms = '/terms';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String portfolio = '/portfolio';
  static const String portfolioManagement = '/portfolio-management';
  static const String securitySettings = '/security-settings';
  static const String editProfile = '/edit-profile';
  static const String editBio = '/edit-bio';
  static const String profileSetupWork = '/profile-setup-work';
  static const String profileSetupProject = '/profile-setup-project';
  static const String interviewScheduling = '/interview-scheduling';

  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    mainWrapper: (_) => const AuthGuard(child: MainWrapper()),
    screenCatalog: (_) => const ScreenCatalogScreen(),
    splash: (_) => const SplashScreen(),
    welcome: (_) => const WelcomeScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    resetPassword: (_) => const ResetPasswordScreen(),
    onboarding: (_) => const OnboardingScreen(),
    onboardingTour: (_) => const OnboardingTourScreen(),
    profileSetup: (_) => const ProfileSetupScreen(),
    profileSetupSummary: (_) => const ProfileSetupSummaryScreen(),
    applications: (_) => const ApplicationsScreen(),
    jobComparison: (_) => const JobComparisonScreen(),
    globalSearch: (_) => const GlobalSearchScreen(),
    advancedSearch: (_) => const AdvancedSearchScreen(),
    savedSearches: (_) => const SavedSearchesScreen(),
    createSavedSearch: (_) => const CreateSavedSearchScreen(),
    searchHistory: (_) => const SearchHistoryScreen(),
    filterJobs: (_) => const FilterJobsScreen(),
    trendingJobs: (_) => const TrendingJobsScreen(),
    recommendedJobs: (_) => const RecommendedJobsScreen(),
    expiredJobs: (_) => const ExpiredJobsScreen(),
    companiesList: (_) => const CompaniesListScreen(),
    companyProfile: (_) => const CompanyProfileScreen(),
    companyJobs: (_) => const CompanyJobsScreen(),
    companyAbout: (_) => const CompanyAboutScreen(),
    companyReviews: (_) => const CompanyReviewsScreen(),
    companyFollowers: (_) => const CompanyFollowersScreen(),
    companyTeam: (_) => const CompanyTeamMembersScreen(),
    companyLocations: (_) => const CompanyLocationsScreen(),
    companyNews: (_) => const CompanyNewsScreen(),
    companyCulture: (_) => const CompanyCultureScreen(),
    resume: (_) => const ResumeScreen(),
    certifications: (_) => const CertificationsScreen(),
    languages: (_) => const LanguagesScreen(),
    jobPreferences: (_) => const JobPreferencesScreen(),
    applicationStatus: (_) => const ApplicationStatusScreen(),
    applicationTimeline: (_) => const ApplicationTimelineScreen(),
    appliedJobDetails: (_) => const AppliedJobDetailsScreen(),
    withdrawApplication: (_) => const WithdrawApplicationScreen(),
    jobRequirements: (_) => const JobRequirementsChecklistScreen(),
    messageSearch: (_) => const MessageSearchScreen(),
    archivedMessages: (_) => const ArchivedMessagesScreen(),
    groupChat: (_) => const GroupChatScreen(),
    voiceCall: (_) => const VoiceCallScreen(),
    videoCall: (_) => const VideoCallScreen(),
    notificationHistory: (_) => const NotificationHistoryScreen(),
    accountSettings: (_) => const AccountSettingsScreen(),
    privacyAndData: (_) => const PrivacyAndDataScreen(),
    paymentMethods: (_) => const PaymentMethodsScreen(),
    premium: (_) => const PremiumScreen(),
    helpCenter: (_) => const HelpCenterScreen(),
    twoFactorAuth: (_) => const TwoFactorAuthScreen(),
    verificationEmail: (_) => const VerificationEmailScreen(),
    accountDeleteSuccess: (_) => const AccountDeleteSuccessScreen(),
    publicProfile: (_) => const PublicProfileScreen(),
    blog: (_) => const BlogScreen(),
    cvTemplates: (_) => const CVTemplatesScreen(),
    referralProgram: (_) => const ReferralProgramScreen(),
    feedback: (_) => const FeedbackScreen(),
    error: (_) => const ErrorScreen(errorCode: '404', errorMessage: 'Không tìm thấy trang'),
    loadingSkeleton: (_) => const LoadingSkeletonScreen(),
    networkError: (_) => const NetworkErrorScreen(),
    privacyPolicy: (_) => const PrivacyPolicyScreen(),
    terms: (_) => const TermsOfServiceScreen(),
    settings: (_) => const SettingsScreen(),
    notifications: (_) => const NotificationScreen(),
    portfolio: (_) => const PortfolioScreen(),
    portfolioManagement: (_) => const PortfolioManagementScreen(),
    securitySettings: (_) => const SecuritySettingsScreen(),
    editProfile: (_) => const EditProfileScreen(),
    editBio: (_) => const EditBioScreen(),
    profileSetupWork: (_) => const WorkProfileSetupScreen(),
    profileSetupProject: (_) => const WorkExperienceDetailScreen(),
    interviewScheduling: (_) => const InterviewSchedulingScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == messageThread) {
      final title = settings.arguments?.toString() ?? 'Tin nhắn';
      return MaterialPageRoute<void>(builder: (_) => MessageThreadScreen(senderName: title));
    }

    if (settings.name == pinnedMessages) {
      final title = settings.arguments?.toString() ?? 'Cuộc trò chuyện';
      return MaterialPageRoute<void>(builder: (_) => PinnedMessagesScreen(conversationName: title));
    }

    if (settings.name == searchResults) {
      final args = settings.arguments;
      if (args is Map) {
        return MaterialPageRoute<void>(
          builder: (_) => SearchResultsScreen(
            query: args['query']?.toString() ?? '',
            location: args['location']?.toString(),
            salary: args['salary']?.toString(),
            category: args['category']?.toString(),
            experience: args['experience']?.toString(),
            employmentTypes: args['employmentTypes']?.toString(),
            minSalary: args['minSalary'] is num ? (args['minSalary'] as num).toDouble() : double.tryParse(args['minSalary']?.toString() ?? ''),
            maxSalary: args['maxSalary'] is num ? (args['maxSalary'] as num).toDouble() : double.tryParse(args['maxSalary']?.toString() ?? ''),
          ),
        );
      }

      final query = settings.arguments?.toString() ?? 'Flutter';
      return MaterialPageRoute<void>(builder: (_) => SearchResultsScreen(query: query));
    }

    if (settings.name == jobCategory) {
      final category = (settings.arguments is Map && (settings.arguments as Map).containsKey('category'))
          ? (settings.arguments as Map)['category'].toString()
          : 'IT';
      final icon = (settings.arguments is Map && (settings.arguments as Map).containsKey('icon'))
          ? (settings.arguments as Map)['icon'].toString()
          : '💼';
      return MaterialPageRoute<void>(
        builder: (_) => JobsByCategoryScreen(category: category, categoryIcon: icon),
      );
    }

    if (settings.name == jobDetail) {
      final job = settings.arguments is JobData
          ? settings.arguments as JobData
          : const JobData(
              id: 1,
              companyId: 0,
              companyLogo: '🏢',
              title: 'Flutter Developer',
              company: 'Tech Corp',
              location: 'Hà Nội',
              salary: '20-30 triệu',
              category: 'IT',
            );
      return MaterialPageRoute<void>(builder: (_) => JobDetailScreen(job: job));
    }

    if (settings.name == companyProfile) {
      final args = settings.arguments;
      if (args is Map) {
        return MaterialPageRoute<void>(
          builder: (_) => CompanyProfileScreen(
            companyId: args['companyId'] is num ? (args['companyId'] as num).toInt() : int.tryParse(args['companyId']?.toString() ?? ''),
            companyName: args['companyName']?.toString() ?? 'Tech Corp',
          ),
        );
      }

      if (args is JobData) {
        return MaterialPageRoute<void>(
          builder: (_) => CompanyProfileScreen(
            companyId: args.companyId,
            companyName: args.company,
          ),
        );
      }

      return MaterialPageRoute<void>(
        builder: (_) => CompanyProfileScreen(companyName: settings.arguments?.toString() ?? 'Tech Corp'),
      );
    }

    if (settings.name == createSavedSearch) {
      final args = settings.arguments;
      if (args is Map) {
        return MaterialPageRoute<void>(
          builder: (_) => CreateSavedSearchScreen(
            initialKeyword: args['keyword']?.toString() ?? '',
            initialLocation: args['location']?.toString(),
            initialSalaryRange: args['salaryRange']?.toString(),
            initialCategory: args['category']?.toString(),
          ),
        );
      }
      return MaterialPageRoute<void>(builder: (_) => const CreateSavedSearchScreen());
    }

    return null;
  }
}
