import { useEffect, useState } from 'react';
import type { SyntheticEvent } from 'react';
import type { Session } from '@supabase/supabase-js';
import { supabase } from './supabaseClient';
import AdminPanel from './AdminPanel';
import { legacyCloudError } from './legacyCloudErrors';

export default function LegacyCloudApp({ onBack }: { onBack: () => void }) {
  const [session, setSession] = useState<Session | null>(null);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  useEffect(() => {
    let live = true;
    supabase.auth.getSession().then(({ data, error }) => {
      if (!live) return;
      if (error) setMessage(legacyCloudError(error));
      else setSession(data.session);
    }).catch(error => { if (live) setMessage(legacyCloudError(error)); });
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, next) => {
      if (live) setSession(next);
    });
    return () => { live = false; subscription.unsubscribe(); };
  }, []);

  async function authenticate(signUp: boolean) {
    if (busy) return;
    if (!email.trim() || !password) { setMessage('E-posta ve şifreyi doldur.'); return; }
    setBusy(true); setMessage('');
    try {
      const { error } = signUp
        ? await supabase.auth.signUp({ email: email.trim(), password })
        : await supabase.auth.signInWithPassword({ email: email.trim(), password });
      if (error) setMessage(legacyCloudError(error));
      else if (signUp) setMessage('Bulut kayıt isteği tamamlandı. E-posta doğrulaması gerekiyorsa gelen kutunu kontrol et.');
    } catch (error) { setMessage(legacyCloudError(error)); }
    finally { setBusy(false); }
  }
  function login(e: SyntheticEvent) { e.preventDefault(); void authenticate(false); }

  return <div className="legacy-cloud">
    <header className="cloud-return"><button onClick={onBack}>← İçerik atölyesine dön</button><span>ESKİ BULUT PANELİ · AYRI SİSTEM</span></header>
    {session ? <AdminPanel session={session} /> : <main className="admin-entry">
      <section className="entry-card">
        <small>BULUT BAĞLANTISI GEREKİR</small><h1>Eski bulut paneli</h1>
        <p>Bu giriş, önceki Supabase deneme paneline aittir. Hazırladığımız soru bankası ve editör onayları burada gösterilmez.</p>
        <p className="entry-notice">Soruları kontrol etmek için giriş yapma. İçerik atölyesi bu tarayıcıda, çevrimdışı ve hesap gerektirmeden çalışır.</p>
        <button className="entry-primary" onClick={onBack}>Sorulara dön · giriş gerekmiyor</button>
        <details><summary>Bulut hesabıyla giriş (gelişmiş)</summary>
          <p>Yalnız yerel Supabase sunucusu <code>127.0.0.1:54321</code> çalışıyorsa kullan.</p>
          <form onSubmit={login}>
            <label>E-posta<input type="email" autoComplete="username" value={email} onChange={e => setEmail(e.target.value)} required disabled={busy} /></label>
            <label>Şifre<input type="password" autoComplete="current-password" value={password} onChange={e => setPassword(e.target.value)} required disabled={busy} /></label>
            <div className="entry-actions"><button type="submit" disabled={busy}>{busy ? 'Bağlanılıyor…' : 'Bulut hesabına giriş yap'}</button><button type="button" disabled={busy} onClick={() => void authenticate(true)}>Bulut hesabı oluştur</button></div>
          </form>
        </details>
        {message && <p role="status" className="entry-notice">{message}</p>}
      </section>
    </main>}
  </div>;
}
