<!DOCTYPE html>
<html lang="en" data-layout-mode="light_mode">


<!-- Mirrored from dreamspos.dreamstechnologies.com/html/template/index.html by HTTrack Website Copier/3.x [XR&CO'2014], Fri, 11 Jul 2025 05:01:08 GMT -->
<head>

	<!-- Meta Tags -->
	<meta charset="utf-8">
	<meta http-equiv="X-UA-Compatible" content="IE=edge">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="Dreams POS is a powerful Bootstrap based Inventory Management Admin Template designed for businesses, offering seamless invoicing, project tracking, and estimates.">
	<meta name="keywords" content="inventory management, admin dashboard, bootstrap template, invoicing, estimates, business management, responsive admin, POS system">
	<meta name="author" content="Dreams Technologies">
	<meta name="robots" content="index, follow">
	<title>Yathra Care</title>

	<script src="{{asset('superadmin_assets/js/theme-script.js')}}"></script>	

	<!-- Favicon -->
	<link rel="shortcut icon" type="image/x-icon" href="{{asset('superadmin_assets/img/favicon.png')}}">

	<!-- Apple Touch Icon -->
	<link rel="apple-touch-icon" sizes="180x180" href="{{asset('superadmin_assets/img/apple-touch-icon.png')}}">

	<!-- Bootstrap CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/css/bootstrap.min.css')}}">

	<!-- Datetimepicker CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/css/bootstrap-datetimepicker.min.css')}}">

	<!-- animation CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/css/animate.css')}}">

	<!-- Select2 CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/select2/css/select2.min.css')}}">

	<!-- Daterangepikcer CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/daterangepicker/daterangepicker.css')}}">

	<!-- Tabler Icon CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/tabler-icons/tabler-icons.min.css')}}">

	<!-- Fontawesome CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/fontawesome/css/fontawesome.min.css')}}">
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/fontawesome/css/all.min.css')}}">

	<!-- Color Picker Css -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/plugins/%40simonwep/pickr/themes/nano.min.css')}}">

	<!-- Main CSS -->
	<link rel="stylesheet" href="{{asset('superadmin_assets/css/style.css')}}">

	<!-- Google Fonts: Plus Jakarta Sans -->
	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

	<!-- Bootstrap Icons -->
	<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

	<!-- SweetAlert2 & Custom Global Styling -->
	<style>
		:root {
			--bg-primary: #f8fafc;
			--bg-secondary: #ffffff;
			--color-blue: #0ea5e9;
			--color-blue-glow: rgba(14, 165, 233, 0.08);
			--color-emerald: #10b981;
			--color-emerald-glow: rgba(16, 185, 129, 0.08);
			--color-rose: #f43f5e;
			--color-rose-glow: rgba(244, 63, 94, 0.08);
			--text-main: #0f172a;
			--text-muted: #64748b;
			--card-border: #e2e8f0;
			--font-family: 'Plus Jakarta Sans', sans-serif;
			--transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
		}

		.page-header {
			display: flex;
			align-items: center;
			justify-content: space-between;
			margin-bottom: 1rem;
		}

		.page-title {
			font-size: 1.15rem;
			font-weight: 800;
			color: var(--text-main);
			letter-spacing: 0.03em;
			text-transform: uppercase;
			margin: 0;
		}

		.page-subtitle {
			font-size: 0.8rem;
			color: var(--text-muted);
			margin: 0.15rem 0 0 0;
		}

		.btn-theme-primary {
			background-color: var(--color-blue);
			color: #ffffff;
			font-weight: 600;
			padding: 0.35rem 0.75rem;
			font-size: 0.8rem;
			border-radius: 6px;
			border: none;
			display: inline-flex;
			align-items: center;
			gap: 0.35rem;
			transition: var(--transition);
			box-shadow: 0 2px 6px rgba(14, 165, 233, 0.15);
		}

		.btn-theme-primary:hover {
			background-color: #0284c7;
			color: #ffffff;
			transform: translateY(-1px);
			box-shadow: 0 4px 10px rgba(14, 165, 233, 0.25);
		}

		.card-custom {
			background-color: var(--bg-secondary);
			border: 1px solid var(--card-border);
			border-radius: 8px;
			box-shadow: 0 2px 6px rgba(15, 23, 42, 0.01);
			overflow: hidden;
		}

		.table-responsive {
			overflow-x: auto;
			width: 100%;
		}

		.data-table {
			width: 100%;
			border-collapse: collapse;
			text-align: left;
			font-size: 0.875rem;
		}

		.data-table th {
			padding: 0.6rem 0.85rem;
			color: var(--text-muted);
			font-weight: 600;
			font-size: 0.8rem;
			border-bottom: 1px solid var(--card-border);
			background-color: #f8fafc;
		}

		.data-table td {
			padding: 0.6rem 0.85rem;
			border-bottom: 1px solid #f1f5f9;
			color: #334155;
			font-size: 0.875rem;
			font-weight: 400;
			vertical-align: middle;
		}

		.data-table tr:hover td {
			background-color: #f8fafc;
		}

		.status-badge {
			display: inline-flex;
			align-items: center;
			gap: 0.3rem;
			padding: 0.2rem 0.55rem;
			border-radius: 9999px;
			font-size: 0.775rem;
			font-weight: 500;
		}

		.status-badge.active {
			background-color: var(--color-emerald-glow);
			color: var(--color-emerald);
		}

		.status-badge.inactive {
			background-color: var(--color-rose-glow);
			color: var(--color-rose);
		}

		.category-pill {
			background-color: #f1f5f9;
			color: #475569;
			padding: 0.2rem 0.6rem;
			border-radius: 5px;
			font-size: 0.875rem;
			font-weight: 400;
		}

		.action-btn-group {
			display: flex;
			align-items: center;
			gap: 0.35rem;
		}

		.btn-action {
			width: 28px;
			height: 28px;
			border-radius: 5px;
			font-size: 0.8rem;
			display: inline-flex;
			align-items: center;
			justify-content: center;
			border: 1px solid var(--card-border);
			background-color: var(--bg-secondary);
			color: var(--text-muted);
			transition: var(--transition);
		}

		.btn-action:hover {
			color: var(--color-blue);
			border-color: var(--color-blue);
			background-color: var(--color-blue-glow);
		}

		.btn-action.delete:hover {
			color: var(--color-rose);
			border-color: var(--color-rose);
			background-color: var(--color-rose-glow);
		}

		/* Custom Neutral Search Bar */
		.custom-search-bar {
			display: flex;
			align-items: center;
			border: 1px solid #cbd5e1;
			border-radius: 8px;
			overflow: hidden;
			background-color: #ffffff;
			width: 240px;
			height: 36px;
			box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
			transition: var(--transition);
		}

		.custom-search-bar:focus-within {
			border-color: #94a3b8;
			box-shadow: 0 0 0 3px rgba(148, 163, 184, 0.15);
		}

		.custom-search-bar .search-input {
			flex: 1;
			border: none;
			outline: none;
			padding: 0.35rem 0.75rem;
			font-size: 0.8rem;
			font-family: var(--font-family);
			color: #0f172a;
			background: transparent;
			min-width: 0;
		}

		.custom-search-bar .search-input::placeholder {
			color: #94a3b8;
		}

		.custom-search-bar .search-btn {
			background-color: #f8fafc;
			color: #64748b;
			border: none;
			border-left: 1px solid #e2e8f0;
			width: 38px;
			height: 100%;
			display: flex;
			align-items: center;
			justify-content: center;
			font-size: 0.85rem;
			cursor: pointer;
			transition: all 0.2s ease;
		}

		.custom-search-bar .search-btn:hover {
			background-color: #f1f5f9;
			color: #0f172a;
		}

		.custom-search-bar .clear-btn {
			background-color: #f8fafc;
			color: #94a3b8;
			border: none;
			border-left: 1px solid #e2e8f0;
			width: 38px;
			height: 100%;
			display: flex;
			align-items: center;
			justify-content: center;
			font-size: 0.85rem;
			cursor: pointer;
			transition: all 0.2s ease;
		}

		.custom-search-bar .clear-btn:hover {
			background-color: #fee2e2;
			color: #ef4444;
		}

		/* Modal styling */
		.modal-content {
			border-radius: 12px;
			border: none;
			box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
		}

		.modal-header {
			border-bottom: 1px solid var(--card-border);
			padding: 0.85rem 1.25rem;
		}

		.modal-title {
			font-weight: 700;
			font-size: 1rem;
			color: var(--text-main);
		}

		/* Global Modal Close Button Override (Light Grey Circle with Dark Cross) */
		.modal .close,
		.modal .btn-close,
		.modal-header .btn-close {
			background-color: #f1f5f9 !important;
			background-image: none !important;
			color: #64748b !important;
			opacity: 1 !important;
			width: 28px !important;
			height: 28px !important;
			border-radius: 50% !important;
			border: 1px solid #cbd5e1 !important;
			padding: 0 !important;
			margin: 0 !important;
			box-shadow: none !important;
			filter: none !important;
			display: inline-flex !important;
			align-items: center !important;
			justify-content: center !important;
			transition: all 0.2s ease !important;
			cursor: pointer !important;
			position: relative !important;
		}

		.modal .close::before,
		.modal .btn-close::before,
		.modal-header .btn-close::before {
			content: "\f00d" !important;
			font-family: "Font Awesome 6 Free", "Font Awesome 5 Free", "FontAwesome" !important;
			font-weight: 900 !important;
			font-size: 0.8rem !important;
			color: #64748b !important;
			line-height: 1 !important;
		}

		.modal .close:hover,
		.modal .btn-close:hover,
		.modal-header .btn-close:hover {
			background-color: #e2e8f0 !important;
			border-color: #94a3b8 !important;
		}

		.modal .close:hover::before,
		.modal .btn-close:hover::before,
		.modal-header .btn-close:hover::before {
			color: #0f172a !important;
		}

		.modal-footer {
			border-top: 1px solid var(--card-border);
			padding: 0.75rem 1.25rem;
		}

		.form-control-custom {
			border: 1px solid var(--card-border);
			border-radius: 6px;
			padding: 0.4rem 0.75rem;
			font-size: 0.825rem;
			transition: var(--transition);
		}

		.form-control-custom:focus {
			outline: none;
			border-color: var(--color-blue);
			box-shadow: 0 0 0 3px var(--color-blue-glow);
		}

		.form-label {
			font-weight: 600;
			font-size: 0.8rem;
			color: #475569;
			margin-bottom: 0.35rem;
		}

		.btn-cancel-custom {
			padding: 0.35rem 0.75rem;
			font-size: 0.8rem;
			border-radius: 6px;
		}

		/* Pagination Styling */
		.pagination-container {
			padding: 0.85rem 1.25rem !important;
			background-color: #ffffff;
		}

		/* Hide redundant inner text from Laravel pagination template */
		.pagination-container nav > div:first-child,
		.pagination-container nav p {
			display: none !important;
		}

		.pagination-container nav {
			display: flex;
			align-items: center;
			margin: 0;
		}

		.pagination-container .pagination {
			margin: 0 !important;
			gap: 6px !important;
			display: flex;
			align-items: center;
		}

		.pagination-container .page-item .page-link {
			border-radius: 6px !important;
			color: #475569;
			background-color: #ffffff;
			border: 1px solid #e2e8f0;
			font-size: 0.825rem;
			padding: 0.35rem 0.75rem;
			font-weight: 500;
			transition: all 0.2s ease;
			display: inline-flex;
			align-items: center;
			justify-content: center;
			min-width: 34px;
			height: 34px;
		}

		.pagination-container .page-item .page-link:hover {
			background-color: #f8fafc;
			color: var(--color-blue);
			border-color: #cbd5e1;
		}

		.pagination-container .page-item.active .page-link {
			background-color: var(--color-blue);
			border-color: var(--color-blue);
			color: #ffffff;
			box-shadow: 0 2px 6px rgba(14, 165, 233, 0.25);
		}

		.pagination-container .page-item.disabled .page-link {
			color: #cbd5e1;
			background-color: #f8fafc;
			border-color: #f1f5f9;
		}

		.swal2-popup {
			font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
			border-radius: 14px !important;
			padding: 1.5rem !important;
			width: 360px !important;
			box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08) !important;
		}
		.swal2-icon {
			width: 3.5rem !important;
			height: 3.5rem !important;
			margin: 0.5rem auto 0.75rem auto !important;
		}
		.swal2-title {
			font-weight: 700 !important;
			font-size: 1.2rem !important;
			color: #0f172a !important;
			padding-top: 0.25rem !important;
		}
		.swal2-html-container {
			color: #64748b !important;
			font-size: 0.85rem !important;
			line-height: 1.5 !important;
			margin-top: 0.4rem !important;
		}
		.swal2-actions {
			margin-top: 1.25rem !important;
			gap: 8px !important;
		}
		.swal2-confirm.btn-danger {
			background-color: #f43f5e !important;
			border-color: #f43f5e !important;
			padding: 0.45rem 1.25rem !important;
			font-size: 0.85rem !important;
			box-shadow: 0 4px 12px rgba(244, 63, 94, 0.2) !important;
			transition: all 0.2s ease-in-out !important;
		}
		.swal2-confirm.btn-danger:hover {
			background-color: #e11d48 !important;
			border-color: #e11d48 !important;
			transform: translateY(-1px) !important;
		}
		.swal2-cancel.btn-light {
			background-color: #f1f5f9 !important;
			border-color: #f1f5f9 !important;
			color: #475569 !important;
			padding: 0.45rem 1.25rem !important;
			font-size: 0.85rem !important;
			transition: all 0.2s ease-in-out !important;
		}
		.swal2-cancel.btn-light:hover {
			background-color: #e2e8f0 !important;
			color: #1e293b !important;
			transform: translateY(-1px) !important;
		}
		.page-wrapper .content {
			padding: 8px 8px 0 8px !important;
		}
		.content > .card {
			border-radius: 5px !important;
			padding: 10px !important;
			width: 100% !important;
			max-width: 100% !important;
			margin: 0 !important;
		}
	</style>
</head>

<body>

	<!-- Main Wrapper -->
	<div class="main-wrapper">

		<!-- Header -->
		<div class="header">
			<div class="main-header">
				<!-- Logo -->
				<div class="header-left active">
					<a href="index.html" class="logo logo-normal">
						<img src="{{asset('superadmin_assets/img/logo.svg')}}" alt="Img">
					</a>
					<a href="index.html" class="logo logo-white">
						<img src="{{asset('superadmin_assets/img/logo-white.svg')}}" alt="Img">
					</a>
					<a href="index.html" class="logo-small">
						<img src="{{asset('superadmin_assets/img/logo-small.png')}}" alt="Img">
					</a>
				</div>
				<!-- /Logo -->
				<a id="mobile_btn" class="mobile_btn" href="#sidebar">
					<span class="bar-icon">
						<span></span>
						<span></span>
						<span></span>
					</span>
				</a>

				<!-- Header Menu -->
				<ul class="nav user-menu">

					<!-- Search -->
					<li class="nav-item nav-searchinputs">
						
					</li>
					<!-- /Search -->

					<li class="nav-item nav-item-box">
						<a href="javascript:void(0);" id="btnFullscreen">
							<i class="ti ti-maximize"></i>
						</a>
					</li>
					<li class="nav-item nav-item-box">
						<a href="email.html">
							<i class="ti ti-mail"></i>
							<span class="badge rounded-pill">1</span>
						</a>
					</li>

					<li class="nav-item nav-item-box">
						<a href="general-settings.html"><i class="ti ti-settings"></i></a>
					</li>
					<li class="nav-item dropdown has-arrow main-drop profile-nav">
						<a href="javascript:void(0);" class="nav-link userset" data-bs-toggle="dropdown">
							<span class="user-info p-0">
								<span class="user-letter">
									<img src="{{asset('superadmin_assets/img/profiles/avator1.jpg')}}" alt="Img" class="img-fluid">
								</span>
							</span>
						</a>
						<div class="dropdown-menu menu-drop-user">
							<div class="profileset d-flex align-items-center">
								<span class="user-img me-2">
									<img src="{{asset('superadmin_assets/img/profiles/avator1.jpg')}}" alt="Img">
								</span> 
								<div>
									<h6 class="fw-medium">{{ Auth::user()->name }}</h6>
									<p>Super Admin</p>
								</div>
							</div>
							<a class="dropdown-item" href="profile.html"><i class="ti ti-user-circle me-2"></i>MyProfile</a>
							<a class="dropdown-item" href="general-settings.html"><i class="ti ti-settings-2 me-2"></i>Settings</a>
							<hr class="my-2">
							<a class="dropdown-item logout pb-0" href="javascript:void(0);" onclick="event.preventDefault(); document.getElementById('logout-form').submit();"><i class="ti ti-logout me-2"></i>Logout</a>
						</div>
					</li>
				</ul>
				<!-- /Header Menu -->

				<!-- Mobile Menu -->
				<div class="dropdown mobile-user-menu">
					<a href="javascript:void(0);" class="nav-link dropdown-toggle" data-bs-toggle="dropdown"
						aria-expanded="false"><i class="fa fa-ellipsis-v"></i></a>
					<div class="dropdown-menu dropdown-menu-right">
						<a class="dropdown-item" href="profile.html">My Profile</a>
						<a class="dropdown-item" href="general-settings.html">Settings</a>
						<a class="dropdown-item" href="javascript:void(0);" onclick="event.preventDefault(); document.getElementById('logout-form').submit();">Logout</a>
					</div>
				</div>
			</div>
		</div>
		<!-- /Header -->

		
		<!-- Sidebar -->
		<div class="sidebar" id="sidebar">
			<!-- Logo -->
			<div class="sidebar-logo active">
				<a href="index.html" class="logo logo-normal">
					<img src="{{asset('superadmin_assets/img/logo.svg')}}" alt="Img">
				</a>
				<a href="index.html" class="logo logo-white">
					<img src="{{asset('superadmin_assets/img/logo-white.svg')}}" alt="Img">
				</a>
				<a href="index.html" class="logo-small">
					<img src="{{asset('superadmin_assets/img/logo-small.png')}}" alt="Img">
				</a>
				<a id="toggle_btn" href="javascript:void(0);">
					<i data-feather="chevrons-left" class="feather-16"></i>
				</a>
			</div>
			<!-- /Logo -->
			
			<div class="sidebar-inner slimscroll">
				<div id="sidebar-menu" class="sidebar-menu">
					<ul>
						<li class="submenu-open">
							<h6 class="submenu-hdr">Main</h6>
							<ul>
								<li class="{{ request()->routeIs('dashboard') ? 'active' : '' }}">
									<a href="{{ route('dashboard') }}" class="{{ request()->routeIs('dashboard') ? 'active' : '' }}"><i class="ti ti-layout-grid fs-16 me-2"></i><span>Dashboard</span></a>
								</li>
								<li class="{{ request()->routeIs('brand.*') ? 'active' : '' }}">
									<a href="{{ route('brand.index') }}" class="{{ request()->routeIs('brand.*') ? 'active' : '' }}"><i class="ti ti-tags fs-16 me-2"></i><span>Brands</span></a>
								</li>
								<li class="submenu">
									<a href="javascript:void(0);" class="{{ request()->routeIs('category.*') || request()->routeIs('subcategory.*') ? 'subdrop active' : '' }}"><i class="ti ti-brand-apple-arcade fs-16 me-2"></i><span>Category</span><span class="menu-arrow"></span></a>
									<ul style="{{ request()->routeIs('category.*') || request()->routeIs('subcategory.*') ? 'display: block;' : '' }}">
										<li><a href="{{ route('category.index') }}" class="{{ request()->routeIs('category.*') ? 'active' : '' }}">Category</a></li>
										<li><a href="{{ route('subcategory.index') }}" class="{{ request()->routeIs('subcategory.*') ? 'active' : '' }}">SubCategory</a></li>
									</ul>
								</li>
								<li class="{{ request()->routeIs('vehicle-type.*') ? 'active' : '' }}">
									<a href="{{ route('vehicle-type.index') }}" class="{{ request()->routeIs('vehicle-type.*') ? 'active' : '' }}"><i class="ti ti-car fs-16 me-2"></i><span>Vehicle Type</span></a>
								</li>
								<li class="{{ request()->routeIs('service.*') ? 'active' : '' }}">
									<a href="{{ route('service.index') }}" class="{{ request()->routeIs('service.*') ? 'active' : '' }}"><i class="ti ti-tools fs-16 me-2"></i><span>Services</span></a>
								</li>
								<li class="{{ request()->routeIs('banner.*') ? 'active' : '' }}">
									<a href="{{ route('banner.index') }}" class="{{ request()->routeIs('banner.*') ? 'active' : '' }}"><i class="ti ti-slideshow fs-16 me-2"></i><span>Slider Banners / Ads</span></a>
								</li>
								<li class="{{ request()->routeIs('demo-video.*') ? 'active' : '' }}">
									<a href="{{ route('demo-video.index') }}" class="{{ request()->routeIs('demo-video.*') ? 'active' : '' }}"><i class="ti ti-video fs-16 me-2"></i><span>Demo Videos</span></a>
								</li>
							</ul>
						</li>
						<li class="submenu-open">
							<h6 class="submenu-hdr">User Management</h6>
							<ul>
								<li class="submenu">
									<a href="javascript:void(0);" class="{{ request()->routeIs('provider.*') ? 'subdrop active' : '' }}"><i class="ti ti-briefcase fs-16 me-2"></i><span>Providers</span><span class="menu-arrow"></span></a>
									<ul style="{{ request()->routeIs('provider.*') ? 'display: block;' : '' }}">
										<li><a href="{{ route('provider.index') }}" class="{{ request()->routeIs('provider.index') ? 'active' : '' }}">All Providers</a></li>
										<li><a href="{{ route('provider.pending') }}" class="{{ request()->routeIs('provider.pending') ? 'active' : '' }}">Pending Applications</a></li>
									</ul>
								</li>
								<li class="{{ request()->routeIs('mechanic.*') ? 'active' : '' }}">
									<a href="{{ route('mechanic.index') }}" class="{{ request()->routeIs('mechanic.*') ? 'active' : '' }}"><i class="ti ti-tool fs-16 me-2"></i><span>Mechanics</span></a>
								</li>
							</ul>
						</li>
						<li class="submenu-open">
							<h6 class="submenu-hdr">Settings</h6>
							<ul>
								<li>
									<a href="javascript:void(0);" onclick="event.preventDefault(); document.getElementById('logout-form').submit();"><i class="ti ti-logout fs-16 me-2"></i><span>Logout</span> </a>
								</li>
							</ul>
						</li>
					</ul>
				</div>
			</div>
		</div>
		<!-- /Sidebar -->

		<div class="page-wrapper">
			<div class="content">
				<div class="card container-fluid px-2" style="border-radius: 5px; padding: 10px;">
				@yield('content')

				</div>
			</div>
			<div class="copyright-footer d-flex align-items-center justify-content-between border-top bg-white gap-3 flex-wrap">
				<p class="fs-13 text-gray-9 mb-0">2014 - 2025 &copy; DreamsPOS. All Right Reserved</p>
				<p>Designed & Developed By <a href="javascript:void(0);" class="link-primary">Dreams</a></p>
			</div>
		</div>

	</div>


	<!-- jQuery -->
	<script src="{{asset('superadmin_assets/js/jquery-3.7.1.min.js')}}"></script>

	<!-- Feather Icon JS -->
	<script src="{{asset('superadmin_assets/js/feather.min.js')}}"></script>

	<!-- Slimscroll JS -->
	<script src="{{asset('superadmin_assets/js/jquery.slimscroll.min.js')}}"></script>

	<!-- Bootstrap Core JS -->
	<script src="{{asset('superadmin_assets/js/bootstrap.bundle.min.js')}}"></script>

	<!-- ApexChart JS -->
	<script src="{{asset('superadmin_assets/plugins/apexchart/apexcharts.min.js')}}"></script>
	<script src="{{asset('superadmin_assets/plugins/apexchart/chart-data.js')}}"></script>

	<!-- Chart JS -->
	<script src="{{asset('superadmin_assets/plugins/chartjs/chart.min.js')}}"></script>
	<script src="{{asset('superadmin_assets/plugins/chartjs/chart-data.js')}}"></script>

	<!-- Daterangepikcer JS -->
	<script src="{{asset('superadmin_assets/js/moment.min.js')}}"></script>
	<script src="{{asset('superadmin_assets/plugins/daterangepicker/daterangepicker.js')}}"></script>

	<!-- Select2 JS -->
	<script src="{{asset('superadmin_assets/plugins/select2/js/select2.min.js')}}"></script>

	<!-- Color Picker JS -->
	<script src="{{asset('superadmin_assets/plugins/%40simonwep/pickr/pickr.es5.min.js')}}"></script>

	<!-- Custom JS -->
	<script src="{{asset('superadmin_assets/js/theme-colorpicker.js')}}"></script>
	<script src="{{asset('superadmin_assets/js/script.js')}}"></script>

	<!-- SweetAlert2 JS CDN -->
	<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
	<script>
		$(document).ready(function() {
			// Auto highlight active sidebar item based on current URL
			var currentUrl = window.location.href.split('#')[0].split('?')[0];
			$('#sidebar-menu a').each(function() {
				if (this.href && this.href !== 'javascript:void(0);' && this.href !== '#') {
					var linkUrl = this.href.split('#')[0].split('?')[0];
					if (currentUrl === linkUrl) {
						$(this).addClass('active');
						var $parentSubmenu = $(this).closest('li.submenu');
						if ($parentSubmenu.length) {
							var $parentA = $parentSubmenu.children('a');
							$parentA.addClass('active subdrop');
							$parentSubmenu.children('ul').show();
						}
					}
				}
			});

			$(document).on('submit', '.delete-form', function(e) {
				e.preventDefault();
				const form = this;
				const confirmMessage = form.getAttribute('data-confirm') || 'Are you sure you want to delete this item?';

				Swal.fire({
					title: 'Confirm Deletion',
					text: confirmMessage,
					icon: 'warning',
					iconColor: '#f43f5e',
					showCancelButton: true,
					confirmButtonText: 'Yes, delete it',
					cancelButtonText: 'Cancel',
					reverseButtons: true,
					customClass: {
						confirmButton: 'btn btn-danger px-4 py-2.5 fw-semibold rounded-3 swal2-confirm',
						cancelButton: 'btn btn-light px-4 py-2.5 fw-semibold rounded-3 swal2-cancel'
					},
					buttonsStyling: false
				}).then((result) => {
					if (result.isConfirmed) {
						form.submit();
					}
				});
			});
		});
	</script>

	<form id="logout-form" action="{{ route('logout') }}" method="POST" style="display: none;">
		@csrf
	</form>
</body>

</html>