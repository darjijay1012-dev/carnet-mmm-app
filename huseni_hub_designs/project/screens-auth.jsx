/* eslint-disable */
// Huseni Hub — Auth Screens (S01-S07)

// ===== S01 Splash =====
const S01_Splash = () => (
  <div className="hh-screen" data-screen-label="01 Splash" style={{background: '#1C2951', color: '#fff', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar dark={true} />
    <div style={{flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 20, paddingBottom: 80}}>
      <div style={{width: 72, height: 72, borderRadius: 20, background: '#E8A020', display: 'grid', placeItems: 'center', fontWeight: 700, fontSize: 38, color: '#1C2951', letterSpacing: -1.5, boxShadow: '0 8px 24px rgba(232,160,32,0.3)'}}>H</div>
      <div style={{textAlign: 'center'}}>
        <div style={{fontWeight: 600, fontSize: 28, color: '#fff', letterSpacing: -0.5}}>Huseni Hub</div>
        <div style={{fontSize: 13, color: 'rgba(255,255,255,0.65)', letterSpacing: 0.3, marginTop: 4}}>Your Stationery, Delivered Smart.</div>
      </div>
    </div>
    <div style={{padding: '0 0 96px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 28}}>
      <div style={{width: 120, height: 3, background: 'rgba(255,255,255,0.15)', borderRadius: 100, overflow: 'hidden'}}>
        <div style={{width: '65%', height: '100%', background: '#E8A020', borderRadius: 100}} />
      </div>
      <div style={{fontSize: 11, color: 'rgba(255,255,255,0.4)'}}>by Huseni Stationery &amp; Paper Mart</div>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

// ===== Onboarding shell =====
const OnboardingShell = ({ step, total, title, body, ctaLabel, illoVariant, showBack = false, fullCta = false }) => (
  <div className="hh-screen" data-screen-label={`0${step + 1} Onboarding ${step}/${total}`} style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{flex: 1, display: 'flex', flexDirection: 'column'}}>
      {/* Illustration */}
      <div style={{margin: 16, marginTop: 8, height: '46%', borderRadius: 16, background: '#EEEDF0', overflow: 'hidden', position: 'relative'}}>
        {illoVariant}
      </div>
      {/* Content */}
      <div style={{padding: '0 24px', flex: 1, display: 'flex', flexDirection: 'column'}}>
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 8}}>
          <div style={{display: 'flex', gap: 6, alignItems: 'center'}}>
            {Array.from({length: total}).map((_, i) => (
              <div key={i} style={{
                width: i === step ? 22 : 6, height: 6, borderRadius: 100,
                background: i === step ? '#E8A020' : '#D0D2DA', transition: 'all 0.3s'
              }} />
            ))}
          </div>
          <div style={{fontSize: 11, color: '#9298A8'}}>0{step + 1} / 0{total}</div>
        </div>
        <h1 style={{fontSize: 24, fontWeight: 600, color: '#1A1A2E', margin: '24px 0 12px', letterSpacing: -0.5, lineHeight: 1.25}}>{title}</h1>
        <p style={{fontSize: 14, color: '#4F5369', lineHeight: 1.6, margin: 0}}>{body}</p>
        <div style={{flex: 1}} />
        {fullCta ? (
          <>
            <button className="hh-btn hh-btn-primary full" style={{marginBottom: 12}}>{ctaLabel}</button>
            <div style={{textAlign: 'center', fontSize: 13, color: '#9298A8', marginBottom: 24}}>
              Already have an account? <span style={{color: '#E8A020', fontWeight: 600}}>Log in</span>
            </div>
          </>
        ) : (
          <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24}}>
            <button className="hh-btn hh-btn-ghost" style={{padding: '0 8px'}}>{showBack ? '← Back' : 'Skip'}</button>
            <button className="hh-btn hh-btn-primary" style={{width: 120, height: 48}}>{ctaLabel}</button>
          </div>
        )}
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// Illustrations (placeholder style — neutral product/scene)
const IlloFlatlay = (
  <div style={{position: 'absolute', inset: 0, display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gridTemplateRows: '1fr 1fr', gap: 8, padding: 16}}>
    <div style={{gridColumn: 'span 2', borderRadius: 10, background: '#FFFFFF', display: 'grid', placeItems: 'center', boxShadow: '0 2px 8px rgba(0,0,0,0.04)', position: 'relative', overflow: 'hidden'}}>
      <div style={{position: 'absolute', inset: 8, borderRadius: 6, background: 'repeating-linear-gradient(135deg, #F5EBD8 0 8px, #EDE0C5 8px 16px)'}} />
      <div className="hh-prod-label" style={{position: 'relative', zIndex: 1}}>NOTEBOOK FLATLAY</div>
    </div>
    <div style={{borderRadius: 10, background: '#1C2951', display: 'grid', placeItems: 'center', color: 'rgba(255,255,255,0.6)'}}>
      <div className="hh-prod-label" style={{background: 'rgba(255,255,255,0.95)', color: '#1C2951'}}>PEN SET</div>
    </div>
    <div style={{borderRadius: 10, background: '#E8A020', display: 'grid', placeItems: 'center'}}>
      <div className="hh-prod-label" style={{background: 'rgba(255,255,255,0.95)'}}>RULER</div>
    </div>
    <div style={{gridColumn: 'span 2', borderRadius: 10, background: '#FFFFFF', display: 'grid', placeItems: 'center', boxShadow: '0 2px 8px rgba(0,0,0,0.04)', position: 'relative', overflow: 'hidden'}}>
      <div style={{position: 'absolute', inset: 8, borderRadius: 6, background: 'linear-gradient(135deg, #F5F3EF 25%, #EEEDF0 25%, #EEEDF0 50%, #F5F3EF 50%, #F5F3EF 75%, #EEEDF0 75%)', backgroundSize: '12px 12px'}} />
      <div className="hh-prod-label" style={{position: 'relative', zIndex: 1}}>GEOMETRY + WATERCOLOUR</div>
    </div>
  </div>
);

const IlloDelivery = (
  <div style={{position: 'absolute', inset: 0, background: '#DBE2EA', overflow: 'hidden'}}>
    {/* Map grid */}
    <svg style={{position: 'absolute', inset: 0, width: '100%', height: '100%'}} viewBox="0 0 400 400" preserveAspectRatio="xMidYMid slice">
      <defs>
        <pattern id="mapgrid" width="40" height="40" patternUnits="userSpaceOnUse">
          <path d="M40 0H0V40" fill="none" stroke="rgba(28,41,81,0.08)" strokeWidth="1" />
        </pattern>
      </defs>
      <rect width="400" height="400" fill="url(#mapgrid)" />
      <path d="M0 200 Q100 180 200 220 T400 200" stroke="rgba(28,41,81,0.15)" strokeWidth="22" fill="none" strokeLinecap="round" />
      <path d="M50 0 L120 150 L180 100 L260 250 L300 400" stroke="rgba(28,41,81,0.12)" strokeWidth="14" fill="none" />
    </svg>
    {/* Delivery box */}
    <div style={{position: 'absolute', top: '34%', left: '50%', transform: 'translate(-50%, -50%)', width: 140, height: 110, background: '#A56D32', borderRadius: 8, boxShadow: '0 12px 32px rgba(0,0,0,0.18)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexDirection: 'column'}}>
      <div style={{width: '88%', height: 28, background: '#E8A020', borderRadius: 3, display: 'grid', placeItems: 'center', fontFamily: 'JetBrains Mono', fontSize: 9, fontWeight: 600, color: '#1C2951'}}>HUSENI HUB</div>
      <div style={{width: '88%', height: 4, background: 'rgba(0,0,0,0.15)', marginTop: 4, borderRadius: 2}} />
      <div style={{width: '70%', height: 4, background: 'rgba(0,0,0,0.15)', marginTop: 3, borderRadius: 2}} />
    </div>
    {/* Pin */}
    <div style={{position: 'absolute', top: '20%', left: '52%', color: '#E63946'}}>
      <HHIcon name="pin" size={32} fill="#E63946" color="#E63946" />
    </div>
    {/* Bottom tag */}
    <div style={{position: 'absolute', bottom: 16, left: 16, padding: '8px 14px', background: '#fff', borderRadius: 100, boxShadow: 'var(--hh-sh-1)', fontSize: 11, fontWeight: 600, color: '#1C2951', display: 'flex', alignItems: 'center', gap: 6}}>
      <HHIcon name="truck" size={14} color="#E8A020" /> Godhra · Panchmahal
    </div>
  </div>
);

const IlloPayment = (
  <div style={{position: 'absolute', inset: 0, background: '#F5F3EF', overflow: 'hidden', display: 'grid', placeItems: 'center'}}>
    {/* Decorative gold rings */}
    <div style={{position: 'absolute', width: 280, height: 280, borderRadius: '50%', border: '2px solid rgba(232,160,32,0.18)'}} />
    <div style={{position: 'absolute', width: 200, height: 200, borderRadius: '50%', border: '2px solid rgba(232,160,32,0.28)'}} />
    {/* Phone */}
    <div style={{width: 130, height: 200, background: '#1C2951', borderRadius: 22, padding: 6, boxShadow: '0 16px 40px rgba(28,41,81,0.25)', position: 'relative'}}>
      <div style={{width: '100%', height: '100%', background: '#fff', borderRadius: 16, padding: 12, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8}}>
        <div style={{width: 36, height: 36, borderRadius: '50%', background: '#E8F5EE', display: 'grid', placeItems: 'center', color: '#2D9B4E', marginTop: 16}}>
          <HHIcon name="check" size={20} color="#2D9B4E" strokeWidth={2.5} />
        </div>
        <div style={{fontSize: 8, fontWeight: 600, color: '#1A1A2E'}}>Payment Success</div>
        <div style={{fontSize: 14, fontWeight: 600, color: '#1A1A2E'}}>₹330</div>
        <div style={{width: '100%', height: 2, background: '#EEEDF0', borderRadius: 100, marginTop: 4}} />
        <div style={{width: '70%', height: 2, background: '#EEEDF0', borderRadius: 100}} />
      </div>
    </div>
    {/* Floating chips */}
    <div style={{position: 'absolute', top: 30, left: 30, padding: '6px 12px', background: '#fff', borderRadius: 100, boxShadow: 'var(--hh-sh-1)', fontSize: 11, fontWeight: 600, color: '#1C2951'}}>UPI</div>
    <div style={{position: 'absolute', top: 70, right: 24, padding: '6px 12px', background: '#1C2951', color: '#fff', borderRadius: 100, fontSize: 11, fontWeight: 600}}>Visa •••• 4242</div>
    <div style={{position: 'absolute', bottom: 36, right: 28, padding: '6px 12px', background: '#E8A020', color: '#1A1A2E', borderRadius: 100, fontSize: 11, fontWeight: 600}}>COD</div>
    <div style={{position: 'absolute', bottom: 26, left: 32, padding: '6px 12px', background: '#fff', borderRadius: 100, boxShadow: 'var(--hh-sh-1)', fontSize: 11, fontWeight: 600, color: '#1C2951'}}>RuPay</div>
  </div>
);

const S02_Onboard = () => <OnboardingShell step={0} total={3} title="Premium Stationery for Every Need" body="From school supplies to office essentials — discover hundreds of quality products from Huseni's trusted collection." ctaLabel="Next →" illoVariant={IlloFlatlay} />;
const S03_Onboard = () => <OnboardingShell step={1} total={3} title="Fast Delivery Across Godhra & Panchmahal" body="Order by evening and get your stationery at your door — same-day delivery available within Godhra city." ctaLabel="Next →" illoVariant={IlloDelivery} showBack />;
const S04_Onboard = () => <OnboardingShell step={2} total={3} title="Pay Your Way — UPI, Cards, or COD" body="Choose from UPI, credit/debit cards, net banking, or simply pay cash on delivery — safe, fast, and flexible." ctaLabel="Get Started" illoVariant={IlloPayment} fullCta />;

// ===== S05 Phone =====
const S05_Phone = () => (
  <div className="hh-screen" data-screen-label="05 Phone Entry" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{padding: '16px 24px 0', display: 'flex'}}>
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
    </div>
    <div style={{padding: '32px 24px', flex: 1, display: 'flex', flexDirection: 'column'}}>
      <div style={{display: 'flex', alignItems: 'center', gap: 10, justifyContent: 'center', marginBottom: 48}}>
        <div style={{width: 36, height: 36, borderRadius: 10, background: '#1C2951', color: '#E8A020', display: 'grid', placeItems: 'center', fontWeight: 700, fontSize: 20}}>H</div>
        <div style={{fontSize: 17, fontWeight: 600}}>Huseni Hub</div>
      </div>
      <h1 style={{fontSize: 24, fontWeight: 600, color: '#1A1A2E', margin: 0, lineHeight: 1.25, letterSpacing: -0.4}}>Enter Your Mobile Number</h1>
      <p style={{fontSize: 14, color: '#4F5369', margin: '8px 0 32px', lineHeight: 1.5}}>We'll send a 6-digit OTP to verify your identity.</p>
      <label className="hh-input-label">Mobile Number</label>
      <div style={{height: 60, background: '#fff', border: '1.5px solid #1C2951', borderRadius: 10, display: 'flex', alignItems: 'center', padding: '0 14px', gap: 12}}>
        <div style={{fontSize: 18}}>🇮🇳</div>
        <div style={{fontWeight: 600, fontSize: 15}}>+91</div>
        <div style={{width: 1, height: 24, background: '#E8E9ED'}} />
        <input className="hh-input" placeholder="98765 43210" defaultValue="98765 43210" style={{border: 'none', height: 'auto', padding: 0, background: 'transparent', fontSize: 16}} />
      </div>
      <button className="hh-btn hh-btn-primary full" style={{marginTop: 24}}>Send OTP</button>
      <div style={{margin: '32px 0 24px', display: 'flex', alignItems: 'center', gap: 12, color: '#9298A8', fontSize: 12}}>
        <div style={{flex: 1, height: 1, background: '#E8E9ED'}} />
        or continue with
        <div style={{flex: 1, height: 1, background: '#E8E9ED'}} />
      </div>
      <button className="hh-btn hh-btn-secondary full">Browse as Guest</button>
      <div style={{flex: 1}} />
      <div style={{textAlign: 'center', fontSize: 11, color: '#9298A8', lineHeight: 1.5}}>
        By continuing, you agree to our<br />
        <span style={{color: '#E8A020', fontWeight: 500}}>Terms of Service</span> and <span style={{color: '#E8A020', fontWeight: 500}}>Privacy Policy</span>
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S06 OTP =====
const S06_OTP = () => {
  const otp = ['9', '4', '8', '2', '', ''];
  return (
    <div className="hh-screen" data-screen-label="06 OTP Verify" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div style={{padding: '16px 24px 0', display: 'flex'}}>
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
      </div>
      <div style={{padding: '32px 24px', flex: 1, display: 'flex', flexDirection: 'column'}}>
        <h1 style={{fontSize: 24, fontWeight: 600, margin: 0, letterSpacing: -0.4}}>Verify Your Number</h1>
        <div style={{margin: '8px 0 40px', fontSize: 14, color: '#4F5369', display: 'flex', alignItems: 'center', gap: 6}}>
          OTP sent to +91 98765 43210
          <HHIcon name="edit" size={14} color="#E8A020" />
        </div>
        <div style={{display: 'flex', gap: 10, justifyContent: 'space-between'}}>
          {otp.map((d, i) => (
            <div key={i} style={{
              width: 50, height: 60, borderRadius: 10, background: '#fff',
              border: `${d ? 2 : 1.5}px solid ${d ? '#1C2951' : '#E8E9ED'}`,
              display: 'grid', placeItems: 'center', fontSize: 24, fontWeight: 600,
              position: 'relative',
            }}>
              {d || (i === 4 ? <div style={{width: 2, height: 24, background: '#1C2951'}} /> : null)}
              {i === 4 && <div style={{position: 'absolute', bottom: 0, left: 8, right: 8, height: 3, background: '#E8A020', borderRadius: 2}} />}
            </div>
          ))}
        </div>
        <div style={{marginTop: 24, fontSize: 13, color: '#9298A8', textAlign: 'center'}}>
          Resend OTP in <span style={{fontWeight: 600, color: '#1A1A2E'}}>0:47</span>
        </div>
        <button className="hh-btn hh-btn-primary full" style={{marginTop: 32}} disabled>Verify OTP</button>
        <div style={{flex: 1}} />
        <div style={{padding: 12, background: '#fff', borderRadius: 10, border: '1px solid #E8E9ED', display: 'flex', alignItems: 'center', gap: 10, fontSize: 12, color: '#4F5369'}}>
          <HHIcon name="lock" size={16} color="#9298A8" /> Your number is encrypted and never shared.
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S07 Profile Setup =====
const S07_ProfileSetup = () => (
  <div className="hh-screen" data-screen-label="07 Profile Setup" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{padding: '16px 24px 0', display: 'flex', justifyContent: 'flex-end'}}>
      <div className="hh-iconbtn"><HHIcon name="close" /></div>
    </div>
    <div style={{padding: '24px 24px 0', overflowY: 'auto', flex: 1}}>
      <h1 style={{fontSize: 24, fontWeight: 600, margin: 0, letterSpacing: -0.4}}>Set Up Your Profile</h1>
      <p style={{fontSize: 14, color: '#4F5369', margin: '6px 0 28px'}}>Help us personalise your experience</p>
      {/* Avatar */}
      <div style={{display: 'flex', justifyContent: 'center', marginBottom: 28}}>
        <div style={{position: 'relative'}}>
          <div style={{width: 84, height: 84, borderRadius: '50%', background: '#EEEDF0', display: 'grid', placeItems: 'center', fontSize: 32, fontWeight: 600, color: '#1C2951'}}>SH</div>
          <div style={{position: 'absolute', bottom: 0, right: 0, width: 28, height: 28, borderRadius: '50%', background: '#E8A020', display: 'grid', placeItems: 'center', border: '2px solid #F5F3EF'}}>
            <HHIcon name="camera" size={14} color="#1A1A2E" strokeWidth={2} />
          </div>
        </div>
      </div>
      {/* Fields */}
      <div style={{display: 'flex', flexDirection: 'column', gap: 16}}>
        <div>
          <label className="hh-input-label">Full Name</label>
          <input className="hh-input" placeholder="Enter your full name" defaultValue="Salim Husain" />
        </div>
        <div>
          <label className="hh-input-label" style={{display: 'flex', gap: 6}}>Email Address <span style={{color: '#9298A8', fontWeight: 400}}>(Optional)</span></label>
          <input className="hh-input" placeholder="your@email.com" />
        </div>
        <div>
          <label className="hh-input-label">Your Pincode</label>
          <input className="hh-input" placeholder="389001" defaultValue="389001" />
          <div style={{fontSize: 12, color: '#2D9B4E', marginTop: 6, display: 'flex', alignItems: 'center', gap: 4}}>
            <HHIcon name="pin" size={12} color="#2D9B4E" /> Godhra, Gujarat
          </div>
        </div>
      </div>
      <button className="hh-btn hh-btn-primary full" style={{marginTop: 32}}>Save &amp; Continue</button>
      <div style={{textAlign: 'center', fontSize: 13, color: '#9298A8', fontWeight: 500, margin: '16px 0 24px'}}>Skip for now</div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

Object.assign(window, { S01_Splash, S02_Onboard, S03_Onboard, S04_Onboard, S05_Phone, S06_OTP, S07_ProfileSetup });
