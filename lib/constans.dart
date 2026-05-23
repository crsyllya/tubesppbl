// =============================================================================
// EventEast — App Constants
// Companion to theme.dart. Contains non-visual constants used across the app.
// =============================================================================

abstract class AppConstants {
  // App identity
  static const appName = 'EventEast';
  static const appTagline = 'Your music events, all in one place';

  // SharedPreferences keys
  static const prefIsLoggedIn    = 'isLoggedIn';
  static const prefUserId        = 'userId';
  static const prefUserName      = 'userName';
  static const prefUserRole      = 'userRole';
  static const prefLastOpenedPage = 'lastOpenedPage';

  // User roles
  static const roleAdmin     = 'admin';
  static const roleOrganizer = 'organizer';
  static const roleVisitor   = 'visitor';

  // Event status values (stored in SQLite)
  static const statusPending  = 'pending';
  static const statusApproved = 'approved';
  static const statusRejected = 'rejected';
  static const statusActive   = 'active';
  static const statusDraft    = 'draft';

  // Database
  static const dbName    = 'eventeast.db';
  static const dbVersion = 1;

  // Table names
  static const tableUsers   = 'users';
  static const tableEvents  = 'events';
  static const tableTickets = 'tickets';

  // Genre options
  static const genres = [
    'Jazz', 'Rock', 'Indie', 'Pop', 'K-Pop', 'DJ/EDM',
    'Festival', 'Showcase', 'Classical', 'Alternative',
  ];

  // Ticket service fee & tax
  static const serviceFee  = 15000.0;  // Rp 15,000 flat
  static const taxRate     = 0.11;     // 11%
  static const platformFee = 0.09;     // 9% platform cut

  // Pagination
  static const pageSize = 20;
}

abstract class AppRoutes {
  // Auth
  static const splash   = '/';
  static const login    = '/login';
  static const register = '/register';

  // Admin
  static const adminDashboard  = '/admin/dashboard';
  static const adminVerify     = '/admin/verify';
  static const adminUsers      = '/admin/users';
  static const adminEvents     = '/admin/events';
  static const adminReports    = '/admin/reports';

  // Organizer
  static const organizerHome       = '/organizer/home';
  static const organizerCreateEvent= '/organizer/create-event';
  static const organizerMyEvents   = '/organizer/my-events';
  static const organizerEventStats = '/organizer/event-stats';

  // Visitor
  static const visitorHome       = '/visitor/home';
  static const visitorExplore    = '/visitor/explore';
  static const visitorEventDetail= '/visitor/event-detail';
  static const visitorCheckout   = '/visitor/checkout';
  static const visitorTickets    = '/visitor/tickets';
  static const visitorTicketView = '/visitor/ticket-view';
  static const visitorWishlist   = '/visitor/wishlist';
  static const visitorProfile    = '/visitor/profile';
}