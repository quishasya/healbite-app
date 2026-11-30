import React, { useState } from 'react';
import { Check, Copy, Layers, Smartphone } from 'lucide-react';
import { CodeExplorer } from './components/CodeExplorer';
import { MobilePreview } from './components/MobilePreview';
import { FLUTTER_FILES } from './data/flutterFiles';

export default function App() {
  const [mobileTab, setMobileTab] = useState<'preview' | 'code'>('preview');
  const [copiedBundle, setCopiedBundle] = useState(false);

  const handleCopyAllDart = async () => {
    const bundle = FLUTTER_FILES.map(
      (f) => `// ==========================================\n// FILE: ${f.path}\n// ==========================================\n\n${f.code}`
    ).join('\n\n');
    try {
      await navigator.clipboard.writeText(bundle);
      setCopiedBundle(true);
      window.setTimeout(() => setCopiedBundle(false), 2000);
    } catch {
      // Clipboard fallback ignored if blocked
    }
  };

  return (
    <div className="min-h-screen bg-[#F8FAFC] text-[#0F172A] flex flex-col">
      {/* Top Bar Contract: 3 zones separated by gap-8 */}
      <header className="bg-white border-b border-slate-200 sticky top-0 z-30">
        <div className="max-w-7xl mx-auto px-6 h-16 flex items-center justify-between gap-8">
          {/* Zone 1: Single text element wordmark */}
          <a
            href="#preview"
            className="text-lg font-bold tracking-tight text-slate-900 whitespace-nowrap shrink-0"
          >
            HealBite Studio
          </a>

          {/* Zone 2: Concise single-line text navigation links */}
          <nav className="hidden md:flex items-center gap-6 text-sm font-medium text-slate-600">
            <a
              href="#preview"
              className="hover:text-slate-900 transition-colors whitespace-nowrap shrink-0"
            >
              UI Preview
            </a>
            <a
              href="#dart-code"
              className="hover:text-slate-900 transition-colors whitespace-nowrap shrink-0"
            >
              Flutter Code
            </a>
            <a
              href="#integration"
              className="hover:text-slate-900 transition-colors whitespace-nowrap shrink-0"
            >
              Repo Integration
            </a>
          </nav>

          {/* Zone 3: 1 primary action */}
          <div className="flex items-center shrink-0">
            <button
              type="button"
              onClick={handleCopyAllDart}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-[#0066FF] hover:bg-blue-700 text-white text-xs font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer"
            >
              {copiedBundle ? (
                <>
                  <Check className="w-3.5 h-3.5" />
                  <span>Semua File Tersalin</span>
                </>
              ) : (
                <>
                  <Copy className="w-3.5 h-3.5" />
                  <span>Copy All Dart Files</span>
                </>
              )}
            </button>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="flex-1 max-w-7xl w-full mx-auto px-6 py-8 space-y-10">
        {/* Intro Strip */}
        <section className="flex flex-col md:flex-row md:items-end justify-between gap-4 border-b border-slate-200 pb-6">
          <div>
            <div className="text-xs font-medium text-slate-500">
              <span>quishasya/healbite-app</span>
              <span className="mx-2" aria-hidden="true">·</span>
              <span>Flutter 3 / Material 3</span>
              <span className="mx-2" aria-hidden="true">·</span>
              <span>Riverpod + Firebase</span>
            </div>
            <h1 className="text-2xl md:text-3xl font-bold text-slate-900 mt-1.5 tracking-tight">
              Profil Saya — Interactive UI &amp; Dart Architecture
            </h1>
          </div>

          {/* Mobile Viewport Switcher */}
          <div className="flex lg:hidden items-center gap-1 p-1 bg-slate-200/70 rounded-xl self-start">
            <button
              type="button"
              onClick={() => setMobileTab('preview')}
              className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg text-xs font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                mobileTab === 'preview'
                  ? 'bg-white text-slate-900 shadow-sm'
                  : 'text-slate-600'
              }`}
            >
              <Smartphone className="w-3.5 h-3.5" />
              <span>Preview UI</span>
            </button>
            <button
              type="button"
              onClick={() => setMobileTab('code')}
              className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg text-xs font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                mobileTab === 'code'
                  ? 'bg-white text-slate-900 shadow-sm'
                  : 'text-slate-600'
              }`}
            >
              <Layers className="w-3.5 h-3.5" />
              <span>Kode Dart ({FLUTTER_FILES.length})</span>
            </button>
          </div>
        </section>

        {/* Primary 2-Column Workspace */}
        <section
          id="preview"
          className="grid grid-cols-1 lg:grid-cols-[400px_minmax(0,1fr)] gap-8 items-start"
        >
          <div
            className={`${
              mobileTab === 'preview' ? 'block' : 'hidden'
            } lg:block`}
          >
            <MobilePreview />
          </div>

          <div
            id="dart-code"
            className={`${
              mobileTab === 'code' ? 'block' : 'hidden'
            } lg:block min-w-0`}
          >
            <CodeExplorer />
          </div>
        </section>

        {/* Repo Integration Guide */}
        <section
          id="integration"
          className="bg-white rounded-2xl border border-slate-200 p-6 md:p-8"
        >
          <h2 className="text-lg font-bold text-slate-900">
            Integrasi ke Repository quishasya/healbite-app
          </h2>
          <p className="text-sm text-slate-600 mt-1 max-w-3xl leading-relaxed">
            Struktur file di atas disusun khusus mengikuti konvensi folder
            feature-first, Riverpod (`flutter_riverpod`), dan Firebase pada repo
            HealBite yang sudah ada.
          </p>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mt-6 pt-6 border-t border-slate-100">
            <div>
              <h3 className="text-sm font-bold text-slate-900">
                01. Penempatan File
              </h3>
              <p className="text-xs text-slate-600 mt-1.5 leading-relaxed">
                Ganti isi <code className="text-slate-800">lib/features/profile/screens/profile_screen.dart</code> dan <code className="text-slate-800">lib/core/widgets/main_nav_shell.dart</code>, lalu tambahkan folder <code className="text-slate-800">models/</code>, <code className="text-slate-800">providers/</code>, <code className="text-slate-800">services/</code>, dan <code className="text-slate-800">widgets/</code> di bawah <code className="text-slate-800">lib/features/profile/</code>.
              </p>
            </div>

            <div>
              <h3 className="text-sm font-bold text-slate-900">
                02. Hook Firebase Auth &amp; Firestore
              </h3>
              <p className="text-xs text-slate-600 mt-1.5 leading-relaxed">
                Lengkapi komentar <code className="text-slate-800">TODO</code> pada <code className="text-slate-800">FirebaseProfileService</code> untuk membaca hasil kuesioner onboarding dari koleksi <code className="text-slate-800">users/&#123;uid&#125;</code> serta menyimpan pembaruan <code className="text-slate-800">personalTriggers</code> dan <code className="text-slate-800">mealReminderSettings</code>.
              </p>
            </div>

            <div>
              <h3 className="text-sm font-bold text-slate-900">
                03. Hook Backend REST API
              </h3>
              <p className="text-xs text-slate-600 mt-1.5 leading-relaxed">
                Hubungkan endpoint analitik scan mingguan, riwayat scan lengkap, dan sinkronisasi trigger di <code className="text-slate-800">HealBiteApiService</code> menggunakan package <code className="text-slate-800">http</code> atau <code className="text-slate-800">dio</code> dengan Firebase ID Token.
              </p>
            </div>
          </div>
        </section>
      </main>
    </div>
  );
}
