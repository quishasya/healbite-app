import React, { useState } from 'react';
import { Check, Copy, Download, FileCode2, FolderTree } from 'lucide-react';
import { FLUTTER_FILES, FlutterFileEntry } from '../data/flutterFiles';

const LAYER_LABELS: Record<FlutterFileEntry['layer'], string> = {
  screens: 'Screen',
  widgets: 'Widgets',
  models: 'Models',
  providers: 'Riverpod',
  services: 'Firebase & API',
  navigation: 'Nav Shell',
};

export const CodeExplorer: React.FC = () => {
  const [selectedPath, setSelectedPath] = useState<string>(
    'lib/features/profile/screens/profile_screen.dart'
  );
  const [copiedPath, setCopiedPath] = useState<string | null>(null);

  const selectedFile =
    FLUTTER_FILES.find((f) => f.path === selectedPath) ?? FLUTTER_FILES[0];

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(selectedFile.code);
      setCopiedPath(selectedFile.path);
      window.setTimeout(() => setCopiedPath(null), 1800);
    } catch {
      // Clipboard fallback ignored if blocked in iframe
    }
  };

  const handleDownloadFile = () => {
    const blob = new Blob([selectedFile.code], { type: 'text/plain;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = selectedFile.label;
    link.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden flex flex-col h-full">
      {/* Top Toolbar */}
      <div className="px-5 py-4 border-b border-slate-200 flex flex-wrap items-center justify-between gap-3 bg-slate-50/70">
        <div className="flex items-center gap-2.5 min-w-0">
          <FileCode2 className="w-4.5 h-4.5 text-[#0066FF] shrink-0" />
          <div className="min-w-0">
            <div className="text-sm font-semibold text-slate-900 truncate font-mono">
              {selectedFile.path}
            </div>
            <div className="text-xs text-slate-500 truncate">
              {selectedFile.description}
            </div>
          </div>
        </div>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={handleDownloadFile}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-slate-200 bg-white hover:bg-slate-50 text-xs font-medium text-slate-700 transition-colors whitespace-nowrap shrink-0 cursor-pointer"
          >
            <Download className="w-3.5 h-3.5" />
            <span>Download .dart</span>
          </button>
          <button
            type="button"
            onClick={handleCopy}
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-[#0066FF] hover:bg-blue-700 text-white text-xs font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer"
          >
            {copiedPath === selectedFile.path ? (
              <>
                <Check className="w-3.5 h-3.5" />
                <span>Tersalin</span>
              </>
            ) : (
              <>
                <Copy className="w-3.5 h-3.5" />
                <span>Copy File</span>
              </>
            )}
          </button>
        </div>
      </div>

      {/* Main Split: File Tree + Code */}
      <div className="grid grid-cols-1 xl:grid-cols-[260px_minmax(0,1fr)] flex-1 min-h-[620px]">
        {/* Repo Tree */}
        <aside className="border-b xl:border-b-0 xl:border-r border-slate-200 bg-slate-50/40 p-3 space-y-1 overflow-y-auto">
          <div className="flex items-center gap-2 px-2.5 py-1.5 text-xs font-semibold text-slate-500">
            <FolderTree className="w-3.5 h-3.5" />
            <span>quishasya/healbite-app</span>
          </div>

          {FLUTTER_FILES.map((file) => {
            const active = file.path === selectedFile.path;
            return (
              <button
                key={file.path}
                type="button"
                onClick={() => setSelectedPath(file.path)}
                className={`w-full text-left px-3 py-2 rounded-xl transition-colors cursor-pointer ${
                  active
                    ? 'bg-[#EBF3FF] text-[#0066FF]'
                    : 'text-slate-700 hover:bg-slate-100'
                }`}
              >
                <div className="text-[12.5px] font-semibold font-mono truncate">
                  {file.label}
                </div>
                <div className="text-[11px] text-slate-500 flex items-center gap-1.5 mt-0.5">
                  <span>{LAYER_LABELS[file.layer]}</span>
                  <span aria-hidden="true">·</span>
                  <span className="truncate font-mono opacity-80">
                    {file.path.replace('lib/', '')}
                  </span>
                </div>
              </button>
            );
          })}
        </aside>

        {/* Dart Source Viewer */}
        <div className="bg-[#0F172A] text-slate-100 overflow-auto max-h-[680px]">
          <pre className="p-5 text-[12.5px] leading-[1.6] font-mono tabular-nums">
            <code>{selectedFile.code}</code>
          </pre>
        </div>
      </div>
    </div>
  );
};
