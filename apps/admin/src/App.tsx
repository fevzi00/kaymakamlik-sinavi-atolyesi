import { Component, lazy, Suspense, useState } from 'react';
import type { ReactNode } from 'react';
import './entry.css';

const LibraryApp = lazy(() => import('./library/LibraryApp'));

class EntryBoundary extends Component<{ children: ReactNode; onBack: () => void }, { failed: boolean }> {
  state = { failed: false };
  static getDerivedStateFromError() { return { failed: true }; }
  render() {
    if (!this.state.failed) return this.props.children;
    return <main className="admin-entry"><section className="entry-card" role="alert">
      <h1>Panel yüklenemedi</h1><p>Yerel kayıtların bu işlemle silinmedi. Geliştirme sunucusunun açık olduğunu kontrol et; ardından sayfayı yenile.</p>
      <button onClick={this.props.onBack}>İçerik atölyesine dön</button>
      <button onClick={() => window.location.reload()}>Sayfayı yeniden yükle</button>
    </section></main>;
  }
}

export default function App() {
  const [attempt, setAttempt] = useState(0);
  function back() { setAttempt(n => n + 1); }
  return <EntryBoundary key={attempt} onBack={back}>
    <Suspense fallback={<main className="admin-entry"><section className="entry-card" role="status"><h1>Sorular hazırlanıyor…</h1></section></main>}>
      <LibraryApp />
    </Suspense>
  </EntryBoundary>;
}
