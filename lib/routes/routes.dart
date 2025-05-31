import 'package:dou_meet/screens/homePage/home_page.dart';
import 'package:dou_meet/screens/login/login.dart';
import 'package:dou_meet/screens/onboarding/onboarding_one.dart';
import 'package:dou_meet/screens/onboarding/onboarding_three.dart';
import 'package:dou_meet/screens/onboarding/onboarding_two.dart';
import 'package:dou_meet/screens/otp/wating_otp.dart';
import 'package:dou_meet/screens/register/register_one.dart';
import 'package:dou_meet/screens/register/register_two.dart';
import 'package:get/get.dart';
import 'package:dou_meet/screens/splashScreen/splash_screen.dart';
import 'package:dou_meet/screens/contacts/contacts.dart';
import 'package:dou_meet/screens/settingPage/settings.dart';
import 'package:dou_meet/screens/settingPage/edit_profile.dart';
import 'package:dou_meet/screens/settingPage/change_password.dart';
import 'package:dou_meet/screens/settingPage/blocked_users.dart';
import 'package:dou_meet/screens/settingPage/delete_myAccount.dart';
import 'package:dou_meet/screens/homePage/channelPage.dart';
import 'package:dou_meet/screens/homePage/registered_channels.dart';
import 'package:dou_meet/screens/settingPage/privacy_policy.dart';
import 'package:dou_meet/screens/settingPage/terms_conditions.dart';
import 'package:dou_meet/screens/viewProfile/view_profile.dart';
import 'package:dou_meet/screens/notifications/notifications.dart';
import 'package:dou_meet/screens/users/users.dart';
import 'package:dou_meet/screens/chatScreen/chat.dart';
import 'package:dou_meet/screens/chatScreen/channelChat.dart';
import 'package:dou_meet/screens/channel_info/channel_info.dart';
import 'package:dou_meet/screens/login/forgot_password_email.dart';
import 'package:dou_meet/screens/login/verify_code.dart';
import 'package:dou_meet/screens/login/reset_password.dart';

class AppRoutes {
  static String splash = '/splash';
  static String onboardingOne = "/onboarding_one";
  static String onboardingTwo = "/onboarding_two";
  static String onboardingThree = "/onboarding_three";
  static String otpWaiting = "/otp_waiting";
  static String homepage = "/homepage";
  static String login = "/login";
  static String contacts = "/contacts";
  static String settings = "/settings";
  static String editProfile = "/editProfile";
  static String changePassword = "/changePassword";
  static String blockedUsers = "/blockedUsers";
  static String deleteAccount = "/deleteAccount";
  static String channel = "/channel";
  static String registerChannel = "/registerChannel";
  static String privacyPolicy = "/privacyPolicy";
  static String conditions = "/conditions";
  static String registerOne = "/register_one";
  static String registerTwo = "/register_two";
  static String viewProfile = "/view_profile";
  static String notifications = "/notifications";
  static String users = "/users";
  static String chat = "/chatP";
  static String channelChat = "/channelChatP";
  static String channelInfo = "/channelInfo";
  static String forgotPasswordEmail = "/forgot_password_email";
  static String verifyCode = "/verify-code";
  static String resetPassword = "/reset-password";
  static List<GetPage> routes = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onboardingOne, page: () => const OnboardingOne()),
    GetPage(name: onboardingTwo, page: () => const OnboardingTwo()),
    GetPage(name: onboardingThree, page: () => const OnboardingThree()),
    GetPage(name: otpWaiting, page: () => const OtpWaiting()),
    GetPage(name: homepage, page: () => const HomePage()),
    GetPage(name: login, page: () => const Login()),
    GetPage(name: registerOne, page: () => const RegisterOne()),
    GetPage(name: registerTwo, page: () => const RegisterTwo()),
    GetPage(name: contacts, page: () => const Contacts()),
    GetPage(name: settings, page: () => const SettingPage()),
    GetPage(name: editProfile, page: () => const EditProfile()),
    GetPage(name: changePassword, page: () => const ChangePassword()),
    GetPage(name: blockedUsers, page: () => const BlockedUsers()),
    GetPage(name: deleteAccount, page: () => const DeleteMyAccount()),
    GetPage(name: channel, page: () => const ChannelPage()),
    GetPage(name: registerChannel, page: () => const RegisterChannelPage()),
    GetPage(name: privacyPolicy, page: () => const PrivacyPolicy()),
    GetPage(name: conditions, page: () => const ConditionsPage()),
    GetPage(name: viewProfile, page: () => const ViewProfile()),
    GetPage(name: notifications, page: () => const NotificationsPage()),
    GetPage(name: users, page: () => const UsersPage()),
    GetPage(name: chat, page: () => const ChatPage()),
    GetPage(name: channelChat, page: () => const ChannelChatPage()),
    GetPage(name: channelInfo, page: () => const ChannelInfo()),
    GetPage(name: forgotPasswordEmail, page: () => const ForgotPasswordEmail()),
    GetPage(name: verifyCode, page: () => const VerifyCode()),
    GetPage(name: resetPassword, page: () => const ResetPassword()),
  ];
}
