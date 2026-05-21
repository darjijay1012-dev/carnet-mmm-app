/* eslint-disable */
// Huseni Hub — Shared UI Components
// All components are exported to window for cross-script use.

// ===== Icons (stroke-based, 24x24) =====
const HHIcon = ({ name, size = 22, color = 'currentColor', fill = 'none', strokeWidth = 1.8 }) => {
  const paths = {
    back: <path d="M15 19l-7-7 7-7" />,
    close: <><path d="M6 6l12 12" /><path d="M18 6l-12 12" /></>,
    search: <><circle cx="11" cy="11" r="7" /><path d="M21 21l-4.3-4.3" /></>,
    bell: <><path d="M6 8a6 6 0 0112 0c0 7 3 9 3 9H3s3-2 3-9" /><path d="M10 21a2 2 0 004 0" /></>,
    cart: <><circle cx="9" cy="20" r="1.5" /><circle cx="18" cy="20" r="1.5" /><path d="M3 4h2.5l2 12h13l2-8H7" /></>,
    pin: <><path d="M12 22s7-7 7-13a7 7 0 10-14 0c0 6 7 13 7 13z" /><circle cx="12" cy="9" r="2.5" /></>,
    chevron: <path d="M9 6l6 6-6 6" />,
    chevronDown: <path d="M6 9l6 6 6-6" />,
    home: <><path d="M3 11l9-7 9 7v9a2 2 0 01-2 2h-4v-7h-6v7H5a2 2 0 01-2-2v-9z" /></>,
    grid: <><rect x="3" y="3" width="7" height="7" rx="1" /><rect x="14" y="3" width="7" height="7" rx="1" /><rect x="3" y="14" width="7" height="7" rx="1" /><rect x="14" y="14" width="7" height="7" rx="1" /></>,
    box: <><path d="M3 8l9-5 9 5v8l-9 5-9-5V8z" /><path d="M3 8l9 5 9-5" /><path d="M12 13v9" /></>,
    user: <><circle cx="12" cy="8" r="4" /><path d="M4 21a8 8 0 0116 0" /></>,
    heart: <path d="M12 21s-7-4.5-9.5-9A5.5 5.5 0 0112 6a5.5 5.5 0 019.5 6c-2.5 4.5-9.5 9-9.5 9z" />,
    heartFill: <path d="M12 21s-7-4.5-9.5-9A5.5 5.5 0 0112 6a5.5 5.5 0 019.5 6c-2.5 4.5-9.5 9-9.5 9z" fill="currentColor" />,
    star: <path d="M12 3l2.6 6 6.4.5-4.9 4.3 1.5 6.4L12 17l-5.6 3.2 1.5-6.4L3 9.5l6.4-.5L12 3z" />,
    starFill: <path d="M12 3l2.6 6 6.4.5-4.9 4.3 1.5 6.4L12 17l-5.6 3.2 1.5-6.4L3 9.5l6.4-.5L12 3z" fill="currentColor" />,
    filter: <path d="M3 5h18M6 12h12M10 19h4" />,
    sliders: <><path d="M4 6h12M20 6h0M4 12h6M14 12h6M4 18h12M20 18h0" /><circle cx="18" cy="6" r="2" /><circle cx="12" cy="12" r="2" /><circle cx="18" cy="18" r="2" /></>,
    sort: <><path d="M7 4v16M4 7l3-3 3 3" /><path d="M17 20V4M14 17l3 3 3-3" /></>,
    plus: <><path d="M12 5v14" /><path d="M5 12h14" /></>,
    minus: <path d="M5 12h14" />,
    check: <path d="M5 12l5 5 9-12" />,
    edit: <><path d="M16 3l5 5-12 12H4v-5L16 3z" /></>,
    camera: <><path d="M3 8a2 2 0 012-2h3l2-3h4l2 3h3a2 2 0 012 2v10a2 2 0 01-2 2H5a2 2 0 01-2-2V8z" /><circle cx="12" cy="13" r="3.5" /></>,
    trash: <><path d="M4 7h16M9 7V4h6v3M6 7l1 14h10l1-14" /></>,
    share: <><circle cx="6" cy="12" r="2.5" /><circle cx="18" cy="6" r="2.5" /><circle cx="18" cy="18" r="2.5" /><path d="M8 11l8-4M8 13l8 4" /></>,
    truck: <><path d="M2 7h11v10H2zM13 11h5l3 3v3h-8z" /><circle cx="6" cy="18" r="2" /><circle cx="17" cy="18" r="2" /></>,
    phone: <path d="M5 4h3l2 5-2.5 1.5a11 11 0 005 5L14 13l5 2v3a2 2 0 01-2 2A15 15 0 013 6a2 2 0 012-2z" />,
    mail: <><rect x="3" y="5" width="18" height="14" rx="2" /><path d="M3 7l9 7 9-7" /></>,
    tag: <><path d="M3 12V5a2 2 0 012-2h7l9 9-9 9-9-9z" /><circle cx="8" cy="8" r="1.5" /></>,
    gift: <><rect x="3" y="9" width="18" height="11" rx="1" /><path d="M3 12h18M12 9v11M8 9a2.5 2.5 0 010-5c2 0 4 5 4 5s-2 0-4 0zM16 9a2.5 2.5 0 000-5c-2 0-4 5-4 5s2 0 4 0z" /></>,
    notebook: <><rect x="5" y="3" width="14" height="18" rx="1.5" /><path d="M9 3v18M9 7h6M9 11h6" /></>,
    pen: <><path d="M16 3l5 5-12 12H4v-5L16 3z" /><path d="M14 5l5 5" /></>,
    paper: <><path d="M6 3h9l5 5v13a1 1 0 01-1 1H6a1 1 0 01-1-1V4a1 1 0 011-1z" /><path d="M15 3v5h5M9 12h6M9 16h6" /></>,
    palette: <path d="M12 3a9 9 0 100 18 2 2 0 002-2 2 2 0 011-1.7 4 4 0 002-3.3A6 6 0 0012 3zM7 11a1 1 0 100-2 1 1 0 000 2zM10 7a1 1 0 100-2 1 1 0 000 2zM15 7a1 1 0 100-2 1 1 0 000 2zM18 11a1 1 0 100-2 1 1 0 000 2z" />,
    cpu: <><rect x="6" y="6" width="12" height="12" rx="1.5" /><rect x="9" y="9" width="6" height="6" rx="0.5" /><path d="M9 3v3M15 3v3M9 18v3M15 18v3M3 9h3M3 15h3M18 9h3M18 15h3" /></>,
    diary: <><rect x="5" y="3" width="14" height="18" rx="1.5" /><path d="M5 7h14M12 11v6M9 14h6" /></>,
    boxes: <><rect x="2" y="11" width="9" height="9" rx="1" /><rect x="13" y="11" width="9" height="9" rx="1" /><rect x="7" y="3" width="10" height="8" rx="1" /></>,
    info: <><circle cx="12" cy="12" r="9" /><path d="M12 8v0M12 11v6" /></>,
    help: <><circle cx="12" cy="12" r="9" /><path d="M9 9a3 3 0 116 0c0 2-3 2-3 4M12 17v.5" /></>,
    logout: <><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4" /><path d="M16 17l5-5-5-5M21 12H9" /></>,
    lock: <><rect x="5" y="11" width="14" height="10" rx="2" /><path d="M8 11V7a4 4 0 018 0v4" /></>,
    wifi: <><path d="M2 9a16 16 0 0120 0M5 13a11 11 0 0114 0M8 17a6 6 0 018 0" /><circle cx="12" cy="20" r="1" /></>,
    wifiOff: <><path d="M3 3l18 18M9 17a4 4 0 016 0M6 13a8 8 0 012-1.5M18 13a8 8 0 00-3-1.7M3 9a16 16 0 015-3.3M21 9a16 16 0 00-10-3" /></>,
    alert: <><path d="M12 3L2 21h20L12 3z" /><path d="M12 10v5M12 18v.5" /></>,
    copy: <><rect x="9" y="9" width="11" height="11" rx="1.5" /><path d="M5 15H4a1 1 0 01-1-1V4a1 1 0 011-1h10a1 1 0 011 1v1" /></>,
    location: <><path d="M12 22s7-7 7-13a7 7 0 10-14 0c0 6 7 13 7 13z" /><circle cx="12" cy="9" r="2.5" /></>,
    upload: <><path d="M12 16V4M8 8l4-4 4 4" /><path d="M4 16v3a1 1 0 001 1h14a1 1 0 001-1v-3" /></>,
    calendar: <><rect x="3" y="5" width="18" height="16" rx="1.5" /><path d="M3 10h18M8 3v4M16 3v4" /></>,
    image: <><rect x="3" y="3" width="18" height="18" rx="2" /><circle cx="9" cy="10" r="2" /><path d="M3 17l5-5 5 4 3-3 5 5" /></>,
    play: <path d="M6 3l14 9-14 9V3z" />,
    chat: <path d="M4 5a2 2 0 012-2h12a2 2 0 012 2v9a2 2 0 01-2 2h-7l-5 4v-4H6a2 2 0 01-2-2V5z" />,
    settings: <><circle cx="12" cy="12" r="3" /><path d="M12 2v3M12 19v3M5 5l2 2M17 17l2 2M2 12h3M19 12h3M5 19l2-2M17 7l2-2" /></>,
    refresh: <><path d="M3 12a9 9 0 0115-6.7L21 8M21 12a9 9 0 01-15 6.7L3 16" /><path d="M21 3v5h-5M3 21v-5h5" /></>,
    flame: <path d="M12 2s5 5 5 10a5 5 0 11-10 0c0-2 1-3 2-4 0 2 1 3 2 3-1-3 1-6 1-9z" />,
    target: <><circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="5" /><circle cx="12" cy="12" r="1.5" fill="currentColor" /></>,
    list: <path d="M4 6h16M4 12h16M4 18h16" />,
    eye: <><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7-10-7-10-7z" /><circle cx="12" cy="12" r="3" /></>,
  };
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={fill} stroke={color} strokeWidth={strokeWidth} strokeLinecap="round" strokeLinejoin="round" style={{flexShrink: 0}}>
      {paths[name] || null}
    </svg>
  );
};

// ===== Status Bar (iOS look) =====
const HHStatusBar = ({ dark = false, time = "9:41" }) => {
  const c = dark ? '#fff' : '#1A1A2E';
  return (
    <div className={`hh-status ${dark ? 'dark' : 'light'}`}>
      <div className="hh-time">{time}</div>
      <div className="hh-status-icons">
        <svg width="17" height="11" viewBox="0 0 17 11"><rect x="0" y="7" width="3" height="4" rx="0.6" fill={c}/><rect x="4.5" y="5" width="3" height="6" rx="0.6" fill={c}/><rect x="9" y="2.5" width="3" height="8.5" rx="0.6" fill={c}/><rect x="13.5" y="0" width="3" height="11" rx="0.6" fill={c}/></svg>
        <svg width="16" height="11" viewBox="0 0 16 11" style={{marginLeft: 2}}><path d="M8 3C10 3 12 3.9 13.4 5.2L14.4 4.2C12.7 2.5 10.4 1.4 8 1.4S3.3 2.5 1.6 4.2L2.6 5.2C4 3.9 6 3 8 3z" fill={c}/><path d="M8 6.2C9.2 6.2 10.3 6.7 11.1 7.5L12.1 6.5C10.9 5.4 9.5 4.7 8 4.7S5.1 5.4 3.9 6.5L4.9 7.5C5.7 6.7 6.8 6.2 8 6.2z" fill={c}/><circle cx="8" cy="9.5" r="1.4" fill={c}/></svg>
        <svg width="26" height="12" viewBox="0 0 26 12" style={{marginLeft: 4}}><rect x="0.5" y="0.5" width="22" height="11" rx="3" stroke={c} strokeOpacity="0.4" fill="none"/><rect x="2" y="2" width="19" height="8" rx="1.6" fill={c}/><path d="M24 3.6V8.4C24.6 8.2 25 7.4 25 6.5C25 5.6 24.6 4.8 24 3.6z" fill={c} fillOpacity="0.4"/></svg>
      </div>
    </div>
  );
};

// ===== Bottom Nav =====
const HHBottomNav = ({ active = 'home', cartCount = 0 }) => {
  const items = [
    {id: 'home', label: 'Home', icon: 'home'},
    {id: 'categories', label: 'Categories', icon: 'grid'},
    {id: 'cart', label: 'Cart', icon: 'cart'},
    {id: 'orders', label: 'Orders', icon: 'box'},
    {id: 'profile', label: 'Profile', icon: 'user'},
  ];
  return (
    <div className="hh-bottomnav">
      {items.map(it => (
        <div key={it.id} className={`hh-bottomnav-item ${active === it.id ? 'active' : ''}`}>
          <div style={{position: 'relative'}}>
            <HHIcon name={it.icon} size={22} strokeWidth={active === it.id ? 2.2 : 1.8} />
            {it.id === 'cart' && cartCount > 0 && (
              <span style={{position: 'absolute', top: -4, right: -8, background: '#E63946', color: '#fff', fontSize: 9, fontWeight: 700, borderRadius: 100, minWidth: 16, height: 16, display: 'grid', placeItems: 'center', padding: '0 4px'}}>{cartCount}</span>
            )}
          </div>
          <span>{it.label}</span>
        </div>
      ))}
    </div>
  );
};

// ===== App Bar =====
const HHAppBar = ({ title, onBack = true, right = null, subtitle = null, center = false }) => (
  <div className="hh-appbar">
    {onBack && (
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
    )}
    <div style={{flex: 1, textAlign: center ? 'center' : 'left'}}>
      <div className="hh-appbar-title" style={{fontSize: 17, lineHeight: 1.2}}>{title}</div>
      {subtitle && <div style={{fontSize: 12, color: 'var(--hh-text-3)', fontWeight: 400}}>{subtitle}</div>}
    </div>
    {right}
  </div>
);

// ===== Product placeholder =====
const HHProdImage = ({ label, variant = 'default', style = {}, badge = null, heart = false, ratio = '1', children }) => {
  const variantClass = variant === 'navy' ? ' navy' : variant === 'cream' ? ' cream' : '';
  return (
    <div className={`hh-prod${variantClass}`} style={{aspectRatio: ratio, width: '100%', ...style}}>
      <div className="hh-prod-label">{label}</div>
      {badge && <div style={{position: 'absolute', top: 8, left: 8, ...badge.style}}>{badge.el}</div>}
      {heart && (
        <div style={{position: 'absolute', top: 8, right: 8, width: 28, height: 28, borderRadius: 8, background: 'rgba(255,255,255,0.95)', display: 'grid', placeItems: 'center', color: heart === 'filled' ? '#E63946' : '#1A1A2E'}}>
          <HHIcon name={heart === 'filled' ? 'heartFill' : 'heart'} size={14} />
        </div>
      )}
      {children}
    </div>
  );
};

// ===== Product Card (Grid) =====
const HHProductCard = ({ brand = 'Classmate', name = 'Spiral Notebook A5 — 200 Pages', price = '₹85', mrp = '₹120', off = '29%', rating = '4.2', imgLabel = 'NOTEBOOK', imgVariant = 'default', badge = null, wishlist = false, style = {} }) => (
  <div className="hh-card" style={{display: 'flex', flexDirection: 'column', overflow: 'hidden', ...style}}>
    <HHProdImage label={imgLabel} variant={imgVariant} ratio="1" badge={badge} heart={wishlist ? 'filled' : true} />
    <div style={{padding: 10, display: 'flex', flexDirection: 'column', gap: 4}}>
      <div style={{fontSize: 10.5, color: 'var(--hh-text-3)', fontWeight: 400, textTransform: 'uppercase', letterSpacing: 0.3}}>{brand}</div>
      <div style={{fontSize: 12.5, color: 'var(--hh-text)', fontWeight: 500, lineHeight: 1.3, display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden', minHeight: 32}}>{name}</div>
      <div style={{display: 'flex', alignItems: 'baseline', gap: 6, marginTop: 2}}>
        <span style={{fontSize: 15, fontWeight: 600}}>{price}</span>
        {mrp && <span style={{fontSize: 11, color: 'var(--hh-text-3)', textDecoration: 'line-through'}}>{mrp}</span>}
        {off && <span style={{fontSize: 10, color: 'var(--hh-success)', fontWeight: 600}}>{off} off</span>}
      </div>
      <div style={{display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: 4}}>
        <div style={{display: 'flex', alignItems: 'center', gap: 4, fontSize: 11, color: 'var(--hh-text-2)'}}>
          <HHIcon name="starFill" size={11} color="var(--hh-accent)" /> {rating}
        </div>
        <button className="hh-btn hh-btn-dark" style={{height: 28, padding: '0 14px', fontSize: 11, fontWeight: 600, borderRadius: 8}}>Add</button>
      </div>
    </div>
  </div>
);

// ===== Category icon chip =====
const HHCatChip = ({ icon = 'notebook', label = 'Notebooks', tint = 'cream', size = 72 }) => {
  const tints = {
    cream: '#F5EBD8', mint: '#E4F2EB', lilac: '#EAE6F2', sky: '#E2ECF5', peach: '#F5E6DC', sage: '#E8EDE2', sand: '#EFE9DD', rose: '#F2E2E5',
  };
  return (
    <div style={{display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6, flexShrink: 0, width: size + 8}}>
      <div style={{width: size, height: size, borderRadius: 16, background: tints[tint], display: 'grid', placeItems: 'center', boxShadow: 'var(--hh-sh-1)', color: 'var(--hh-primary)'}}>
        <HHIcon name={icon} size={30} />
      </div>
      <span style={{fontSize: 10.5, fontWeight: 500, color: 'var(--hh-text)', textAlign: 'center', lineHeight: 1.2, minHeight: 24}}>{label}</span>
    </div>
  );
};

// ===== Screen Shell — wraps a 393×852 screen with status bar & home indicator =====
const HHScreenShell = ({ children, dark = false, time = "9:41", label = '', noChrome = false, noHome = false }) => (
  <div className="hh-screen" data-screen-label={label}>
    {!noChrome && <HHStatusBar dark={dark} time={time} />}
    <div style={{flex: 1, overflow: 'hidden', display: 'flex', flexDirection: 'column', position: 'absolute', top: noChrome ? 0 : 54, left: 0, right: 0, bottom: noHome ? 0 : 34}}>
      {children}
    </div>
    {!noHome && <div className={`hh-home-indicator ${dark ? 'light' : ''}`} />}
  </div>
);

// ===== Pill Tabs =====
const HHPillTabs = ({ items, active, style = {} }) => (
  <div className="hh-hscroll" style={{padding: '0 16px', gap: 8, ...style}}>
    {items.map(it => (
      <div key={it} className={`hh-chip ${active === it ? 'gold' : 'outline'}`} style={{height: 34}}>{it}</div>
    ))}
  </div>
);

// Export
Object.assign(window, {
  HHIcon, HHStatusBar, HHBottomNav, HHAppBar, HHProdImage, HHProductCard, HHCatChip, HHScreenShell, HHPillTabs
});
