import { useMemo, useState } from 'react';
import { Check, Copy, FileCode2, X } from 'lucide-react';

const rawDartModules = import.meta.glob('../../lib/**/*.dart', {
  query: '?raw',
  import: 'default',
  eager: true,
}) as Record<string, string>;

const rawPubspecModules = import.meta.glob('../../pubspec.yaml', {
  query: '?raw',
  import: 'default',
  eager: true,
}) as Record<string, string>;

interface FlutterSourceModalProps {
  open: boolean;
  onClose: () => void;
}

export function FlutterSourceModal({ open, onClose }: FlutterSourceModalProps) {
  const files = useMemo(() => {
    const entries: { path: string; content: string }[] = [];
    for (const [k, v] of Object.entries(rawPubspecModules)) {
      entries.push({ path: k.replace('../../', ''), content: v });
    }
    for (const [k, v] of Object.entries(rawDartModules)) {
      entries.push({ path: k.replace('../../', ''), content: v });
    }
    return entries.sort((a, b) => a.path.localeCompare(b.path));
  }, []);

  const [selectedPath, setSelectedPath] = useState<string>(
    files.find((f) => f.path === 'lib/main.dart')?.path ?? files[0]?.path ?? ''
  );
  const [copied, setCopied] = useState(false);

  if (!open) return null;

  const activeFile =
    files.find((f) => f.path === selectedPath) ?? files[0] ?? null;

  const handleCopy = async () => {
    if (!activeFile) return;
    try {
      await navigator.clipboard.writeText(activeFile.content);
      setCopied(true);
      setTimeout(() => setCopied(false), 1600);
    } catch {
      // Clipboard may be unavailable in restricted contexts
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/75 backdrop-blur-sm flex items-center justify-center p-3 sm:p-6"
      role="dialog"
      aria-modal="true"
    >
      <div className="w-full max-w-6xl h-[85dvh] rounded-2xl bg-[#0B0B14] border border-[#2A2945] flex flex-col overflow-hidden">
        <header className="px-5 py-3.5 bg-[#131322] border-b border-[#2A2945] flex items-center justify-between gap-4 shrink-0">
          <div className="flex items-center gap-2.5 min-w-0">
            <FileCode2 className="w-5 h-5 text-[#9275FF] shrink-0" />
            <div className="min-w-0">
              <h2 className="text-sm font-semibold text-white truncate">
                Flutter &amp; Dart Source Files
              </h2>
              <p className="text-xs text-[#A5A3B5] tabular-nums">
                {files.length} files in pubspec.yaml &amp; lib/
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {activeFile && (
              <button
                type="button"
                onClick={handleCopy}
                className="min-h-[38px] px-3 py-1.5 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-medium text-white hover:border-[#9275FF]/50 inline-flex items-center gap-1.5"
              >
                {copied ? (
                  <Check className="w-3.5 h-3.5 text-[#4ADE80]" />
                ) : (
                  <Copy className="w-3.5 h-3.5 text-[#9275FF]" />
                )}
                <span>{copied ? 'Copied' : 'Copy file'}</span>
              </button>
            )}
            <button
              type="button"
              onClick={onClose}
              aria-label="Close Flutter source viewer"
              className="w-9 h-9 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-[#A5A3B5] hover:text-white"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </header>

        <div className="flex-1 min-h-0 grid grid-cols-1 md:grid-cols-12">
          <aside className="md:col-span-4 border-b md:border-b-0 md:border-r border-[#2A2945] overflow-y-auto bg-[#131322]/60 p-2.5 max-h-48 md:max-h-none">
            {files.map((file) => {
              const active = file.path === activeFile?.path;
              return (
                <button
                  key={file.path}
                  type="button"
                  onClick={() => setSelectedPath(file.path)}
                  className={`w-full text-left px-3 py-2 rounded-lg text-xs font-mono truncate transition-colors ${
                    active
                      ? 'bg-[#9275FF]/20 text-white border border-[#9275FF]/40'
                      : 'text-[#A5A3B5] hover:text-white hover:bg-[#1A1930]/60'
                  }`}
                >
                  {file.path}
                </button>
              );
            })}
          </aside>

          <main className="md:col-span-8 overflow-auto p-4 bg-[#0B0B14]">
            {activeFile ? (
              <pre className="text-xs leading-relaxed font-mono text-[#E2E0F0] whitespace-pre">
                {activeFile.content}
              </pre>
            ) : (
              <p className="text-sm text-[#A5A3B5]">No Dart files found.</p>
            )}
          </main>
        </div>
      </div>
    </div>
  );
}
