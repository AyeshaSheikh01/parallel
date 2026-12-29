import { useState } from 'react';
import { History, RefreshCw, Search, Trash2, X } from 'lucide-react';
import { DecisionCategory, DecisionSession } from '../types/parallel';

interface HistoryViewProps {
  sessions: DecisionSession[];
  onReopen: (sessionId: string) => void;
  onViewReport: (sessionId: string) => void;
  onDelete: (sessionId: string) => void;
  onStartNew: () => void;
}

const CATEGORIES: ('All' | DecisionCategory)[] = [
  'All',
  'Education',
  'Career',
  'Relocation',
  'Finance',
  'Relationships',
  'Personal',
];

type SortOption = 'newest' | 'oldest' | 'mostScenarios';

export function HistoryView({
  sessions,
  onReopen,
  onViewReport,
  onDelete,
  onStartNew,
}: HistoryViewProps) {
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState<'All' | DecisionCategory>('All');
  const [sortBy, setSortBy] = useState<SortOption>('newest');
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [pendingDelete, setPendingDelete] = useState<DecisionSession | null>(
    null
  );

  const filtered = sessions
    .filter((s) => {
      const matchesQuery =
        !query.trim() ||
        s.title.toLowerCase().includes(query.toLowerCase()) ||
        s.category.toLowerCase().includes(query.toLowerCase());
      const matchesCategory = category === 'All' || s.category === category;
      return matchesQuery && matchesCategory;
    })
    .sort((a, b) => {
      if (sortBy === 'newest') return b.updatedAt.localeCompare(a.updatedAt);
      if (sortBy === 'oldest') return a.updatedAt.localeCompare(b.updatedAt);
      return b.scenarios.length - a.scenarios.length;
    });

  const handleRefresh = () => {
    setIsRefreshing(true);
    setTimeout(() => setIsRefreshing(false), 550);
  };

  return (
    <div className="space-y-5 pb-8">
      <div className="flex items-center justify-between gap-3">
        <h1 className="text-2xl font-bold text-white">History</h1>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={handleRefresh}
            aria-label="Refresh history"
            className="w-10 h-10 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-[#A5A3B5] hover:text-white transition-colors"
          >
            <RefreshCw
              className={`w-4 h-4 ${isRefreshing ? 'animate-spin text-[#9275FF]' : ''}`}
            />
          </button>

          <select
            value={sortBy}
            onChange={(e) => setSortBy(e.target.value as SortOption)}
            aria-label="Sort decisions"
            className="min-h-[40px] px-3 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-medium text-white focus:outline-none focus:border-[#9275FF]"
          >
            <option value="newest">Newest first</option>
            <option value="oldest">Oldest first</option>
            <option value="mostScenarios">Most scenarios</option>
          </select>
        </div>
      </div>

      {/* Search */}
      <div className="relative">
        <Search className="w-4 h-4 text-[#A5A3B5] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
        <input
          type="text"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search decisions or categories..."
          className="w-full min-h-[46px] pl-10 pr-10 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white placeholder-[#6E6C80] focus:outline-none focus:border-[#9275FF]"
        />
        {query && (
          <button
            type="button"
            onClick={() => setQuery('')}
            aria-label="Clear search"
            className="w-8 h-8 rounded-lg flex items-center justify-center text-[#A5A3B5] hover:text-white absolute right-2 top-1/2 -translate-y-1/2"
          >
            <X className="w-4 h-4" />
          </button>
        )}
      </div>

      {/* Category Filter Buttons */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
        {CATEGORIES.map((cat) => {
          const active = category === cat;
          return (
            <button
              key={cat}
              type="button"
              onClick={() => setCategory(cat)}
              className={`min-h-[38px] px-3.5 py-1.5 rounded-xl text-xs font-medium transition-colors whitespace-nowrap shrink-0 border ${
                active
                  ? 'bg-[#9275FF] border-[#9275FF] text-white'
                  : 'bg-[#1A1930] border-[#2A2945] text-[#A5A3B5] hover:text-white'
              }`}
            >
              {cat}
            </button>
          );
        })}
      </div>

      {isRefreshing ? (
        <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] py-14 flex flex-col items-center justify-center gap-3">
          <div className="w-9 h-9 rounded-full border-2 border-[#9275FF] border-t-transparent animate-spin" />
          <p className="text-sm text-[#A5A3B5]">
            Refreshing your decision timeline...
          </p>
        </div>
      ) : filtered.length === 0 ? (
        <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] px-6 py-12 text-center space-y-3">
          <div className="w-12 h-12 mx-auto rounded-full bg-[#9275FF]/15 border border-[#9275FF]/30 flex items-center justify-center">
            <History className="w-5 h-5 text-[#9275FF]" />
          </div>
          <h2 className="text-base font-semibold text-white">
            {query || category !== 'All'
              ? 'No matching decisions'
              : 'No saved decisions yet'}
          </h2>
          <p className="text-sm text-[#A5A3B5] max-w-md mx-auto">
            {query || category !== 'All'
              ? 'Try clearing your search or category filter.'
              : 'Start a new decision exploration from Home to build your personal history.'}
          </p>
          <button
            type="button"
            onClick={() => {
              if (query || category !== 'All') {
                setQuery('');
                setCategory('All');
              } else {
                onStartNew();
              }
            }}
            className="min-h-[44px] px-5 py-2.5 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors"
          >
            {query || category !== 'All' ? 'Clear filters' : 'Start a decision'}
          </button>
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((session) => {
            const isCompleted = session.status === 'completed';
            return (
              <article
                key={session.id}
                className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-3"
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="space-y-1 min-w-0">
                    <h2 className="text-base font-semibold text-white">
                      {session.title}
                    </h2>
                    <p className="text-xs text-[#A5A3B5] tabular-nums">
                      {session.category} · {session.updatedAt} ·{' '}
                      {session.scenarios.length} scenarios
                    </p>
                  </div>

                  <button
                    type="button"
                    onClick={() => setPendingDelete(session)}
                    aria-label={`Delete ${session.title}`}
                    className="w-10 h-10 rounded-xl flex items-center justify-center text-[#6E6C80] hover:text-[#F87171] hover:bg-[#F87171]/10 transition-colors shrink-0"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>

                <div className="flex items-center justify-between pt-1">
                  <span
                    className={`text-xs font-semibold ${
                      isCompleted ? 'text-[#4ADE80]' : 'text-[#6C8CFF]'
                    }`}
                  >
                    {isCompleted ? 'Completed' : 'In Progress'}
                  </span>

                  <div className="flex items-center gap-2">
                    {isCompleted && (
                      <button
                        type="button"
                        onClick={() => onViewReport(session.id)}
                        className="min-h-[38px] px-3 py-1.5 rounded-xl text-xs font-semibold text-[#A5A3B5] hover:text-white transition-colors"
                      >
                        View report
                      </button>
                    )}
                    <button
                      type="button"
                      onClick={() => onReopen(session.id)}
                      className="min-h-[38px] px-3.5 py-1.5 rounded-xl bg-[#21203B] border border-[#2A2945] text-xs font-semibold text-[#9275FF] hover:text-white hover:border-[#9275FF]/50 transition-colors"
                    >
                      Reopen
                    </button>
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {/* Delete Confirmation Modal */}
      {pendingDelete && (
        <div
          className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4"
          role="dialog"
          aria-modal="true"
        >
          <div className="w-full max-w-md rounded-2xl bg-[#1A1930] border border-[#2A2945] p-6 space-y-4">
            <h2 className="text-lg font-semibold text-white">
              Delete decision session?
            </h2>
            <p className="text-sm text-[#A5A3B5] leading-relaxed">
              Remove &ldquo;{pendingDelete.title}&rdquo; and its explored scenarios from your local history?
            </p>
            <div className="flex items-center justify-end gap-2.5 pt-2">
              <button
                type="button"
                onClick={() => setPendingDelete(null)}
                className="min-h-[42px] px-4 py-2 rounded-xl bg-[#131322] border border-[#2A2945] text-sm font-medium text-white hover:border-[#9275FF]/40"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  onDelete(pendingDelete.id);
                  setPendingDelete(null);
                }}
                className="min-h-[42px] px-4 py-2 rounded-xl bg-[#F87171] text-sm font-semibold text-white hover:brightness-105"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
