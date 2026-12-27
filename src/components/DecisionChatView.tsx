import { useEffect, useRef, useState } from 'react';
import { ArrowLeft, ArrowUp, CheckCircle2, FileText, GitBranch } from 'lucide-react';
import { CONVERSATION_STAGES } from '../data/mockData';
import { DecisionSession } from '../types/parallel';
import { ParallelLogo } from './ParallelLogo';

interface DecisionChatViewProps {
  session: DecisionSession;
  onBack: () => void;
  onSendMessage: (text: string) => void;
  onOpenFutures: () => void;
  onOpenReport: () => void;
  isTyping: boolean;
}

export function DecisionChatView({
  session,
  onBack,
  onSendMessage,
  onOpenFutures,
  onOpenReport,
  isTyping,
}: DecisionChatViewProps) {
  const [input, setInput] = useState('');
  const bottomRef = useRef<HTMLDivElement | null>(null);

  const stageIndex = CONVERSATION_STAGES.findIndex((s) => s.id === session.stage);
  const currentStage = CONVERSATION_STAGES[Math.max(0, stageIndex)];
  const lastMsg = session.messages[session.messages.length - 1];
  const suggestions = lastMsg?.suggestedResponses ?? [];
  const canOpenFutures = stageIndex >= 2 || session.messages.length >= 3;

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [session.messages.length, isTyping]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!input.trim() || isTyping) return;
    onSendMessage(input.trim());
    setInput('');
  };

  const handleSuggestion = (label: string) => {
    if (isTyping) return;
    if (label === 'Explore parallel futures') {
      onOpenFutures();
      return;
    }
    if (
      label === 'Open final decision report' ||
      label === 'Generate final decision report'
    ) {
      onOpenReport();
      return;
    }
    onSendMessage(label);
  };

  return (
    <div className="flex flex-col h-[calc(100dvh-5rem)] lg:h-[calc(100dvh-3rem)] rounded-2xl bg-[#131322] border border-[#2A2945] overflow-hidden">
      {/* Top Bar */}
      <header className="px-4 py-3 bg-[#0B0B14] border-b border-[#2A2945] flex items-center justify-between gap-3 shrink-0">
        <div className="flex items-center gap-3 min-w-0">
          <button
            type="button"
            onClick={onBack}
            aria-label="Back"
            className="w-10 h-10 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-white hover:border-[#9275FF]/50 transition-colors shrink-0"
          >
            <ArrowLeft className="w-4 h-4" />
          </button>
          <div className="min-w-0">
            <ParallelLogo size={18} showWordmark />
            <p className="text-xs text-[#A5A3B5] truncate mt-0.5">
              {session.title}
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={onOpenReport}
          className="min-h-[40px] px-3.5 py-2 rounded-xl bg-[#1A1930] border border-[#9275FF]/35 text-xs font-semibold text-[#9275FF] hover:text-white hover:bg-[#9275FF]/20 transition-colors inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <FileText className="w-3.5 h-3.5" />
          <span>Report</span>
        </button>
      </header>

      {/* Stage Progress */}
      <div className="px-4 py-3 bg-[#131322] border-b border-[#2A2945] shrink-0">
        <div className="flex items-center gap-2 text-xs mb-2">
          <span className="font-semibold text-[#9275FF] tabular-nums">
            Stage {Math.max(1, stageIndex + 1)} of {CONVERSATION_STAGES.length}
          </span>
          <span className="text-[#6E6C80]" aria-hidden="true">·</span>
          <span className="font-semibold text-white truncate">
            {currentStage.label}
          </span>
        </div>
        <div className="grid grid-cols-6 gap-1.5">
          {CONVERSATION_STAGES.map((stage, idx) => {
            const active = idx <= stageIndex;
            return (
              <div
                key={stage.id}
                title={stage.label}
                className={`h-1 rounded-full transition-colors ${
                  active
                    ? 'bg-gradient-to-r from-[#9275FF] to-[#6C8CFF]'
                    : 'bg-[#2A2945]'
                }`}
              />
            );
          })}
        </div>
      </div>

      {/* Quick Action Bar for Futures / Report */}
      {canOpenFutures && (
        <div className="px-4 py-2.5 bg-[#1A1930]/75 border-b border-[#2A2945] flex items-center gap-2.5 shrink-0">
          <button
            type="button"
            onClick={onOpenFutures}
            className="flex-1 min-h-[40px] px-3 py-2 rounded-xl bg-[#131322] border border-[#9275FF]/40 text-xs font-semibold text-white hover:border-[#9275FF] transition-colors inline-flex items-center justify-center gap-1.5 whitespace-nowrap"
          >
            <GitBranch className="w-3.5 h-3.5 text-[#9275FF]" />
            <span>Explore Futures</span>
          </button>
          <button
            type="button"
            onClick={onOpenReport}
            className="flex-1 min-h-[40px] px-3 py-2 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-xs font-semibold text-white hover:brightness-105 transition-all inline-flex items-center justify-center gap-1.5 whitespace-nowrap"
          >
            <CheckCircle2 className="w-3.5 h-3.5" />
            <span>Final Report</span>
          </button>
        </div>
      )}

      {/* Messages Area */}
      <div className="flex-1 overflow-y-auto px-4 py-5 space-y-4">
        {session.messages.map((msg) => {
          const isUser = msg.sender === 'user';
          return (
            <div
              key={msg.id}
              className={`flex items-start gap-2.5 ${
                isUser ? 'justify-end' : 'justify-start'
              }`}
            >
              {!isUser && (
                <div className="w-8 h-8 rounded-full bg-[#1A1930] border border-[#9275FF]/35 flex items-center justify-center shrink-0 mt-0.5">
                  <ParallelLogo size={16} showWordmark={false} />
                </div>
              )}
              <div
                className={`max-w-[85%] sm:max-w-[75%] px-4 py-3 text-[14.5px] leading-relaxed whitespace-pre-line ${
                  isUser
                    ? 'bg-gradient-to-br from-[#9275FF] to-[#6C8CFF] text-white rounded-2xl rounded-br-sm'
                    : 'bg-[#1A1930] border border-[#2A2945] text-white rounded-2xl rounded-bl-sm'
                }`}
              >
                {msg.text}
              </div>
            </div>
          );
        })}

        {isTyping && (
          <div className="flex items-center gap-2.5 justify-start">
            <div className="w-8 h-8 rounded-full bg-[#1A1930] border border-[#9275FF]/35 flex items-center justify-center shrink-0">
              <ParallelLogo size={16} showWordmark={false} />
            </div>
            <div className="px-4 py-3.5 rounded-2xl bg-[#1A1930] border border-[#2A2945] flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-[#9275FF] animate-bounce [animation-delay:0ms]" />
              <span className="w-1.5 h-1.5 rounded-full bg-[#9275FF] animate-bounce [animation-delay:150ms]" />
              <span className="w-1.5 h-1.5 rounded-full bg-[#9275FF] animate-bounce [animation-delay:300ms]" />
            </div>
          </div>
        )}
        <div ref={bottomRef} />
      </div>

      {/* Suggested Responses */}
      {!isTyping && suggestions.length > 0 && (
        <div className="px-4 pb-2.5 flex items-center gap-2 overflow-x-auto shrink-0">
          {suggestions.map((item) => (
            <button
              key={item}
              type="button"
              onClick={() => handleSuggestion(item)}
              className="min-h-[38px] px-3.5 py-1.5 rounded-xl bg-[#21203B] border border-[#9275FF]/35 text-xs font-medium text-white hover:bg-[#9275FF]/20 transition-colors whitespace-nowrap shrink-0"
            >
              {item}
            </button>
          ))}
        </div>
      )}

      {/* Composer */}
      <form
        onSubmit={handleSubmit}
        className="p-3 bg-[#0B0B14] border-t border-[#2A2945] flex items-center gap-2.5 shrink-0"
      >
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Share your thoughts or constraints..."
          className="flex-1 min-h-[46px] px-4 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white placeholder-[#6E6C80] focus:outline-none focus:border-[#9275FF]"
        />
        <button
          type="submit"
          disabled={!input.trim() || isTyping}
          aria-label="Send message"
          className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#9275FF] to-[#6C8CFF] disabled:opacity-40 text-white flex items-center justify-center shrink-0 hover:brightness-105 active:scale-95 transition-all"
        >
          <ArrowUp className="w-5 h-5" />
        </button>
      </form>
    </div>
  );
}
