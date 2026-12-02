@extends('superadmin.layout')
@section('content')
    <!-- Google Fonts: Plus Jakarta Sans for modern layout -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons for UI vector icon set -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <style>
        :root {
            --bg-primary: #f8fafc;
            --bg-secondary: #ffffff;
            --color-blue: #0ea5e9;
            --color-blue-glow: rgba(14, 165, 233, 0.08);
            --color-amber: #f59e0b;
            --color-amber-glow: rgba(245, 158, 11, 0.08);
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

        .main-content {
            flex-grow: 1;
            max-width: 1600px;
            width: 100%;
            margin: 0 auto;
            display: flex;
            flex-direction: column;
            gap: 2rem;
            animation: fadeIn 0.5s cubic-bezier(0.16, 1, 0.3, 1);
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(8px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .welcome-hero {
            background: linear-gradient(135deg, #eef6fc 0%, #ffffff 100%);
            border: 1px solid var(--card-border);
            border-radius: 20px;
            padding: 1.25rem 2.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 4px 15px rgba(15, 23, 42, 0.02);
        }

        .welcome-title {
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: -0.025em;
            margin-bottom: 0.35rem;
        }

        .welcome-desc {
            font-size: 0.92rem;
            color: var(--text-muted);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 1.25rem;
        }

        .stat-card {
            background-color: var(--bg-secondary);
            border: 1px solid var(--card-border);
            border-radius: 16px;
            padding: 1.5rem;
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.01);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(15, 23, 42, 0.04);
            border-color: rgba(14, 165, 233, 0.2);
        }

        .stat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .stat-title {
            font-size: 0.8rem;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .stat-icon {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
        }

        .stat-icon.primary { background: rgba(14, 165, 233, 0.1); color: #0ea5e9; }
        .stat-icon.warning { background: rgba(245, 158, 11, 0.1); color: #f59e0b; }
        .stat-icon.success { background: rgba(16, 185, 129, 0.1); color: #10b981; }
        .stat-icon.danger { background: rgba(244, 63, 94, 0.1); color: #f43f5e; }
        .stat-icon.purple { background: rgba(168, 85, 247, 0.1); color: #a855f7; }

        .stat-value {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-main);
            letter-spacing: -0.03em;
            line-height: 1;
        }

        .panel-card {
            background-color: var(--bg-secondary);
            border: 1px solid var(--card-border);
            border-radius: 16px;
            padding: 1.5rem;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.01);
        }

        .panel-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1.25rem;
            padding-bottom: 0.75rem;
            border-bottom: 1px solid var(--card-border);
        }

        .panel-title {
            font-size: 1rem;
            font-weight: 700;
            color: var(--text-main);
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin: 0;
        }
    </style>

    <!-- Main Container -->
    <main class="main-content">
        
        <!-- Welcome Hero Alert Banner -->
        <section class="welcome-hero">
            <div>
                <h2 class="welcome-title">Yathra Care Platform Overview</h2>
                <p class="welcome-desc mb-0">Live database-backed telemetry covering registered providers, approvals, service classifications, and customer satisfaction.</p>
            </div>
            <a href="{{ route('provider.index') }}" class="btn btn-primary px-3 py-2 fw-semibold">
                <i class="ti ti-users me-1"></i>Manage Providers
            </a>
        </section>

        <!-- Stats Grid (Database Computed) -->
        <section class="stats-grid">
            <!-- 1. Total Providers -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Total Providers</span>
                    <div class="stat-icon primary"><i class="bi bi-buildings"></i></div>
                </div>
                <span class="stat-value">{{ $totalProviders }}</span>
                <span class="text-muted small">Registered on platform</span>
            </div>

            <!-- 2. Pending Approvals -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Under Review</span>
                    <div class="stat-icon warning"><i class="bi bi-hourglass-split"></i></div>
                </div>
                <span class="stat-value text-warning">{{ $pendingApprovals }}</span>
                <span class="text-muted small"><a href="{{ route('provider.pending') }}" class="text-decoration-none text-warning fw-semibold">Review Pending Applications →</a></span>
            </div>

            <!-- 3. Approved Providers -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Approved</span>
                    <div class="stat-icon success"><i class="bi bi-check-circle-fill"></i></div>
                </div>
                <span class="stat-value text-success">{{ $approvedProviders }}</span>
                <span class="text-muted small">Active on network</span>
            </div>

            <!-- 4. Rejected & Suspended -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Rejected / Suspended</span>
                    <div class="stat-icon danger"><i class="bi bi-x-circle-fill"></i></div>
                </div>
                <span class="stat-value text-danger">{{ $rejectedProviders + $suspendedProviders }}</span>
                <span class="text-muted small">{{ $rejectedProviders }} Rejected, {{ $suspendedProviders }} Suspended</span>
            </div>

            <!-- 5. Average Rating -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Avg Customer Rating</span>
                    <div class="stat-icon warning"><i class="bi bi-star-fill"></i></div>
                </div>
                <div class="d-flex align-items-baseline gap-1">
                    <span class="stat-value text-dark">{{ $averageCustomerRating !== null ? number_format($averageCustomerRating, 1) : 'N/A' }}</span>
                    @if($averageCustomerRating !== null)
                        <span class="text-muted fw-semibold">/ 10</span>
                    @endif
                </div>
                <span class="text-muted small">{{ $totalReviews }} Verified Reviews</span>
            </div>

            <!-- 6. Drivers & Mechanics -->
            <div class="stat-card">
                <div class="stat-header">
                    <span class="stat-title">Drivers & Mechanics</span>
                    <div class="stat-icon purple"><i class="bi bi-person-gear"></i></div>
                </div>
                <span class="stat-value">{{ $totalDrivers + $totalMechanics }}</span>
                <span class="text-muted small">{{ $totalDrivers }} Drivers, {{ $totalMechanics }} Mechanics</span>
            </div>
        </section>

        <!-- Two Column Panel Section -->
        <div class="row g-4">
            
            <!-- Left Column: Providers Grouped by Business Type (All 19) -->
            <div class="col-lg-7">
                <section class="panel-card h-100">
                    <div class="panel-header">
                        <h3 class="panel-title">
                            <i class="bi bi-grid-fill text-primary"></i>
                            Providers Grouped by Business Type (19 Categories)
                        </h3>
                        <span class="badge bg-light text-muted border">Live Count</span>
                    </div>

                    <div class="row g-2" style="max-height: 480px; overflow-y: auto;">
                        @foreach($providersByBusinessType as $title => $count)
                        <div class="col-md-6">
                            <div class="d-flex align-items-center justify-content-between p-2 px-3 border rounded bg-light">
                                <span class="fw-semibold text-dark small">{{ $title }}</span>
                                <span class="badge {{ $count > 0 ? 'bg-primary' : 'bg-secondary' }}">{{ $count }}</span>
                            </div>
                        </div>
                        @endforeach
                    </div>
                </section>
            </div>

            <!-- Right Column: Recent Activity & Reviews -->
            <div class="col-lg-5">
                <!-- Recent Registrations -->
                <section class="panel-card mb-4">
                    <div class="panel-header">
                        <h3 class="panel-title">
                            <i class="bi bi-clock-history text-primary"></i>
                            Recent Provider Registrations
                        </h3>
                    </div>

                    <div class="d-flex flex-column gap-2">
                        @forelse($recentProviders as $rp)
                        <div class="d-flex justify-content-between align-items-center p-2 border rounded">
                            <div>
                                <a href="{{ route('provider.show', $rp->id) }}" class="fw-bold text-dark text-decoration-none">
                                    {{ $rp->business_name ?? 'Provider #'.$rp->id }}
                                </a>
                                <div class="text-muted small">{{ $rp->owner_name ?? 'No Owner' }} &bull; {{ $rp->created_at ? $rp->created_at->diffForHumans() : '' }}</div>
                            </div>
                            <div>
                                @if($rp->status == 'APPROVED')
                                    <span class="badge bg-success">Approved</span>
                                @elseif($rp->status == 'UNDER_REVIEW')
                                    <span class="badge bg-warning text-dark">Under Review</span>
                                @else
                                    <span class="badge bg-light text-dark">{{ $rp->status }}</span>
                                @endif
                            </div>
                        </div>
                        @empty
                        <div class="text-center py-3 text-muted">No provider registrations yet.</div>
                        @endforelse
                    </div>
                </section>

                <!-- Recent Customer Reviews -->
                <section class="panel-card">
                    <div class="panel-header">
                        <h3 class="panel-title">
                            <i class="bi bi-chat-quote-fill text-warning"></i>
                            Latest Customer Reviews
                        </h3>
                    </div>

                    <div class="d-flex flex-column gap-2">
                        @forelse($recentReviews as $rr)
                        <div class="p-2 border rounded">
                            <div class="d-flex justify-content-between align-items-center mb-1">
                                <span class="fw-bold small">{{ $rr->provider->business_name ?? 'Provider' }}</span>
                                <span class="badge bg-warning text-dark fw-bold">★ {{ $rr->rating }}/10</span>
                            </div>
                            @if($rr->review_text)
                                <p class="mb-1 text-muted small italic">"{{ Str::limit($rr->review_text, 80) }}"</p>
                            @endif
                            <div class="text-muted" style="font-size: 11px;">By {{ $rr->customer_name }} &bull; {{ $rr->created_at->diffForHumans() }}</div>
                        </div>
                        @empty
                        <div class="text-center py-3 text-muted">No customer reviews recorded yet.</div>
                        @endforelse
                    </div>
                </section>
            </div>

        </div>

    </main>
@endsection