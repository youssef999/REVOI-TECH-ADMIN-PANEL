import 'package:flutter/widgets.dart';
import 'package:lucide_icons_lite/lucide_icons_lite.dart';

/// Unified Icon sizes across the entire dashboard.
class AppIconSize {
  AppIconSize._();

  static const double sm = 16.0;
  static const double md = 20.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

/// Single Icon source of truth (`lucide_icons_lite`) — no mixing icon packs.
class AppIcons {
  AppIcons._();

  // Navigation
  static const IconData dashboard = LucideIcons.layoutDashboard;
  static const IconData orders = LucideIcons.shoppingBag;
  static const IconData products = LucideIcons.package;
  static const IconData tasks = LucideIcons.clipboardList;
  static const IconData offers = LucideIcons.tag;
  static const IconData providers = LucideIcons.userCheck;
  static const IconData users = LucideIcons.users;
  static const IconData ads = LucideIcons.megaphone;
  static const IconData rates = LucideIcons.star;
  static const IconData notifications = LucideIcons.bell;
  static const IconData bell = LucideIcons.bell;
  static const IconData send = LucideIcons.send;
  static const IconData settings = LucideIcons.settings;

  // Brand & Auth
  static const IconData brand = LucideIcons.zap;
  static const IconData login = LucideIcons.logIn;
  static const IconData logout = LucideIcons.logOut;
  static const IconData lock = LucideIcons.lock;
  static const IconData shield = LucideIcons.shieldCheck;

  // Actions
  static const IconData search = LucideIcons.search;
  static const IconData add = LucideIcons.plus;
  static const IconData edit = LucideIcons.pencil;
  static const IconData delete = LucideIcons.trash2;
  static const IconData view = LucideIcons.eye;
  static const IconData eyeOff = LucideIcons.eyeOff;
  static const IconData refresh = LucideIcons.refreshCw;
  static const IconData upload = LucideIcons.upload;
  static const IconData externalLink = LucideIcons.externalLink;
  static const IconData link = LucideIcons.link;
  static const IconData copy = LucideIcons.copy;
  static const IconData filter = LucideIcons.slidersHorizontal;

  // UI & Layout
  static const IconData sun = LucideIcons.sun;
  static const IconData moon = LucideIcons.moon;
  static const IconData language = LucideIcons.globe;
  static const IconData chevronLeft = LucideIcons.chevronLeft;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData menu = LucideIcons.menu;
  static const IconData close = LucideIcons.x;
  static const IconData check = LucideIcons.check;

  // Status & Feedback
  static const IconData success = LucideIcons.checkCircle;
  static const IconData error = LucideIcons.xCircle;
  static const IconData warning = LucideIcons.alertTriangle;
  static const IconData info = LucideIcons.info;
  static const IconData alert = LucideIcons.alertCircle;
  static const IconData empty = LucideIcons.inbox;
  static const IconData clock = LucideIcons.clock;

  // Metrics & Entities
  static const IconData trendingUp = LucideIcons.trendingUp;
  static const IconData trendingDown = LucideIcons.trendingDown;
  static const IconData currency = LucideIcons.dollarSign;
  static const IconData wallet = LucideIcons.wallet;
  static const IconData percent = LucideIcons.percent;
  static const IconData award = LucideIcons.award;
  static const IconData chart = LucideIcons.barChart2;
  static const IconData pieChart = LucideIcons.pieChart;
  static const IconData location = LucideIcons.mapPin;
  static const IconData phone = LucideIcons.phone;
  static const IconData email = LucideIcons.mail;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData image = LucideIcons.image;
  static const IconData video = LucideIcons.video;
  static const IconData car = LucideIcons.car;
  static const IconData camera = LucideIcons.camera;
  static const IconData wrench = LucideIcons.wrench;
  static const IconData store = LucideIcons.store;
  static const IconData home = LucideIcons.home;
  static const IconData portfolio = LucideIcons.briefcase;
  static const IconData folder = LucideIcons.folderOpen;
  static const IconData comment = LucideIcons.messageSquare;
  static const IconData fileText = LucideIcons.fileText;
  static const IconData layers = LucideIcons.layers;
}
