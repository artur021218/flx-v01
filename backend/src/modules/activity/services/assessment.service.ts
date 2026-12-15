import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma, type RuntimeAttempt } from '@prisma/client';
import { ActivitySessionRepository } from '../repositories/activity-session.repository';
import { PrismaService } from '../../../core/database/prisma';

type AssessmentComputation = {
  overallScore: number | null;
  fluencyScore: number | null;
  vocabularyScore: number | null;
  grammarScore: number | null;
  pronunciationScore: number | null;
  confidenceScore: number | null;
  feedback: {
    summary: string;
    strengths: string[];
    improvements: string[];
    recommendation: string;
  };
  activityXp: number;
};

type AssessmentContext = {
  title?: string | null;
  description?: string | null;
  topicTitles: string[];
};

const COMPETENCY_IDS = {
  fluency: 'Speaking',
  vocabulary: 'Vocabulary',
  grammar: 'Grammar',
  pronunciation: 'Pronunciation',
} as const;

export function calculateActivityXp(overallScore: number | null | undefined): number {
  if (overallScore == null) return 0;
  return Math.round(overallScore * 0.5) + 10;
}

/**
 * Regra fechada (CLINE B) de evolução do ÍNDICE GERAL de competência.
 *
 * Distinção conceitual:
 * - `sessionScore` = resultado daquela sessão/aula (fotografia do desempenho);
 * - `currentIndex` = índice geral consolidado da competência.
 *
 * O resultado da sessão pode subir ou descer; o índice geral:
 * - nunca diminui por causa de uma sessão pior (sessão <= índice → mantém);
 * - não salta direto para uma sessão melhor (sessão > índice →
 *   ceil((índice + resultado) / 2) — ponderação conservadora).
 *
 * Sem índice prévio (primeira prática) assume o resultado da sessão como base.
 */
export function computeCompetencyIndex(
  currentIndex: number | null | undefined,
  sessionScore: number,
): number {
  if (currentIndex == null) return sessionScore;
  if (sessionScore <= currentIndex) return currentIndex;
  return Math.ceil((currentIndex + sessionScore) / 2);
}

export function deriveAssessmentFromAttempts(
  attempts: RuntimeAttempt[],
  context: AssessmentContext,
): AssessmentComputation {
  const orderedAttempts = [...attempts].sort(
    (a, b) => a.createdAt.getTime() - b.createdAt.getTime(),
  );
  const transcripts = orderedAttempts
    .map((attempt) => normalizeTranscript(attempt.transcript))
    .filter((transcript): transcript is string => transcript.length > 0);

  const allWords = transcripts.flatMap(tokenizeTranscript);
  const uniqueWords = new Set(allWords);
  const totalWords = allWords.length;
  const totalDurationMs = orderedAttempts.reduce(
    (sum, attempt) => sum + Math.max(attempt.durationMs ?? 0, 0),
    0,
  );

  const grammarScore = totalWords > 0 ? scoreGrammar(transcripts) : null;
  const vocabularyScore = totalWords > 0 ? scoreVocabulary(transcripts, context) : null;
  const fluencyScore = totalWords > 0 ? scoreFluency(transcripts, totalDurationMs, uniqueWords.size) : null;
  const pronunciationScore = null;
  const confidenceScore = null;

  const weightedScores: Array<{ value: number | null; weight: number }> = [
    { value: grammarScore, weight: 0.35 },
    { value: vocabularyScore, weight: 0.35 },
    { value: fluencyScore, weight: 0.3 },
  ];

  const availableScores = weightedScores.filter(
    (entry): entry is { value: number; weight: number } => entry.value != null,
  );

  const overallScore =
    availableScores.length > 0
      ? clamp(
          Math.round(
            availableScores.reduce((sum, entry) => sum + entry.value * entry.weight, 0) /
              availableScores.reduce((sum, entry) => sum + entry.weight, 0),
          ),
          0,
          100,
        )
      : null;

  const feedback = buildFeedback({
    overallScore,
    grammarScore,
    vocabularyScore,
    fluencyScore,
    pronunciationScore,
    hasAttempts: orderedAttempts.length > 0,
    hasTranscript: transcripts.length > 0,
  });

  return {
    overallScore,
    fluencyScore,
    vocabularyScore,
    grammarScore,
    pronunciationScore,
    confidenceScore,
    feedback,
    activityXp: calculateActivityXp(overallScore),
  };
}

@Injectable()
export class RuntimeAssessmentService {
  constructor(
    private readonly sessionRepo: ActivitySessionRepository,
    private readonly prisma: PrismaService,
  ) {}

  async getAssessment(sessionId: string) {
    const assessment = await this.prisma.runtimeAssessment.findFirst({
      where: { sessionId },
      include: { feedback: true },
    });
    if (!assessment) throw new NotFoundException('Assessment not found');
    return assessment;
  }

  async generate(sessionId: string) {
    const existing = await this.prisma.runtimeAssessment.findFirst({
      where: { sessionId },
      include: { feedback: true },
    });
    if (existing) return existing;

    const session = await this.sessionRepo.findById(sessionId);
    if (!session) throw new NotFoundException('Session not found');

    const attempts = await this.prisma.runtimeAttempt.findMany({
      where: { sessionId },
      orderBy: { createdAt: 'asc' },
    });

    const computation = deriveAssessmentFromAttempts(attempts, {
      title: session.activity?.title,
      description: session.activity?.description,
      topicTitles: session.activity?.topics?.map((topic) => topic.title).filter(Boolean) ?? [],
    });

    try {
      const result = await this.prisma.$transaction(async (tx) => {
        const concurrent = await tx.runtimeAssessment.findFirst({
          where: { sessionId },
          include: { feedback: true },
        });
        if (concurrent) return concurrent;

        const assessment = await tx.runtimeAssessment.create({
          data: {
            sessionId,
            overallScore: computation.overallScore,
            fluencyScore: computation.fluencyScore,
            pronunciationScore: computation.pronunciationScore,
            grammarScore: computation.grammarScore,
            vocabularyScore: computation.vocabularyScore,
            confidenceScore: computation.confidenceScore,
          },
        });

        await tx.feedback.upsert({
          where: { assessmentId: assessment.id },
          create: {
            assessmentId: assessment.id,
            summary: computation.feedback.summary,
            strengths: computation.feedback.strengths,
            improvements: computation.feedback.improvements,
            recommendation: computation.feedback.recommendation,
          },
          update: {
            summary: computation.feedback.summary,
            strengths: computation.feedback.strengths,
            improvements: computation.feedback.improvements,
            recommendation: computation.feedback.recommendation,
          },
        });

        await this.persistCompetencyProgress(tx, session.userId, computation);
        await this.persistLearningState(tx, session.userId, computation.activityXp);

        return tx.runtimeAssessment.findUniqueOrThrow({
          where: { id: assessment.id },
          include: { feedback: true },
        });
      });

      return result;
    } catch (error: any) {
      // @@unique([sessionId]): corrida concorrente perdeu o insert — a
      // transação foi abortada; relê o assessment vencedor (idempotente).
      if (error?.code === 'P2002') {
        const winner = await this.prisma.runtimeAssessment.findFirst({
          where: { sessionId },
          include: { feedback: true },
        });
        if (winner) return winner;
      }
      throw error;
    }
  }

  private async persistCompetencyProgress(
    tx: Prisma.TransactionClient,
    userId: string,
    computation: AssessmentComputation,
  ) {
    const updates: Array<{ competencyId: string; score: number | null }> = [
      { competencyId: COMPETENCY_IDS.vocabulary, score: computation.vocabularyScore },
      { competencyId: COMPETENCY_IDS.grammar, score: computation.grammarScore },
      { competencyId: COMPETENCY_IDS.fluency, score: computation.fluencyScore },
      { competencyId: COMPETENCY_IDS.pronunciation, score: computation.pronunciationScore },
    ];

    for (const update of updates) {
      if (update.score == null) continue;

      const existing = await tx.competencyProgress.findUnique({
        where: {
          userId_competencyId: {
            userId,
            competencyId: update.competencyId,
          },
        },
      });

      const nextIndex = computeCompetencyIndex(
        existing?.currentScore ?? null,
        update.score,
      );

      await tx.competencyProgress.upsert({
        where: {
          userId_competencyId: {
            userId,
            competencyId: update.competencyId,
          },
        },
        create: {
          userId,
          competencyId: update.competencyId,
          currentScore: nextIndex,
          previousScore: existing?.currentScore ?? null,
        },
        update: {
          previousScore: existing?.currentScore ?? null,
          currentScore: nextIndex,
        },
      });
    }
  }

  private async persistLearningState(
    tx: Prisma.TransactionClient,
    userId: string,
    activityXp: number,
  ) {
    const existing = await tx.learningState.findUnique({ where: { userId } });

    if (!existing) {
      await tx.learningState.create({
        data: {
          userId,
          xp: activityXp,
          lastLessonAt: new Date(),
        },
      });
      return;
    }

    await tx.learningState.update({
      where: { userId },
      data: {
        xp: existing.xp + activityXp,
        lastLessonAt: new Date(),
      },
    });
  }
}

function buildFeedback(input: {
  overallScore: number | null;
  grammarScore: number | null;
  vocabularyScore: number | null;
  fluencyScore: number | null;
  pronunciationScore: number | null;
  hasAttempts: boolean;
  hasTranscript: boolean;
}) {
  if (!input.hasAttempts) {
    return {
      summary: 'Nenhuma tentativa foi registrada nesta sessão, então não foi possível gerar avaliação da prática.',
      strengths: ['Sem dados suficientes para identificar pontos fortes nesta sessão.'],
      improvements: ['Grave ao menos uma resposta para que gramática, vocabulário e fluência possam ser avaliados.'],
      recommendation: 'Conclua uma nova tentativa com fala transcrita para liberar feedback detalhado.',
    };
  }

  if (!input.hasTranscript) {
    return {
      summary: 'As tentativas foram registradas, mas sem transcrição utilizável para avaliação textual.',
      strengths: ['A sessão registrou tentativas, mas ainda sem texto suficiente para análise linguística.'],
      improvements: ['Verifique a captura/transcrição da fala para permitir avaliação de gramática, vocabulário e fluência.'],
      recommendation: 'Repita a prática com transcrição completa antes de interpretar progresso pedagógico.',
    };
  }

  const scored = [
    { key: 'grammar', label: 'gramática', score: input.grammarScore },
    { key: 'vocabulary', label: 'vocabulário', score: input.vocabularyScore },
    { key: 'fluency', label: 'fluência', score: input.fluencyScore },
  ].filter((item): item is { key: string; label: string; score: number } => item.score != null);

  const highest = [...scored].sort((a, b) => b.score - a.score)[0];
  const lowest = [...scored].sort((a, b) => a.score - b.score)[0];

  const strengths = highest
    ? [`Melhor resultado desta sessão em ${highest.label} (${highest.score}/100).`]
    : ['Sem competência mensurável suficiente para destacar ponto forte.'];

  const improvements = lowest
    ? [`Principal oportunidade de evolução em ${lowest.label} (${lowest.score}/100).`]
    : ['Sem base suficiente para indicar melhoria específica.'];

  if (input.pronunciationScore == null) {
    improvements.push('Pronúncia ainda não foi medida, porque a sessão não possui fonte acústica confiável para essa competência.');
  }

  const recommendation =
    lowest?.key === 'fluency'
      ? 'Na próxima prática, desenvolva respostas um pouco mais completas e conectadas para aumentar continuidade da fala.'
      : lowest?.key === 'grammar'
        ? 'Na próxima prática, revise estrutura de frases e concordância antes de responder.'
        : lowest?.key === 'vocabulary'
          ? 'Na próxima prática, tente variar mais palavras úteis e usar termos ligados ao tema da atividade.'
          : 'Continue praticando com respostas completas para ampliar base de avaliação real.';

  const summary =
    input.overallScore != null
      ? `Avaliação real gerada a partir das transcrições da sessão. Resultado geral: ${input.overallScore}/100.`
      : 'A sessão foi registrada, mas não houve dados textuais suficientes para calcular nota geral.';

  return {
    summary,
    strengths,
    improvements,
    recommendation,
  };
}

function scoreGrammar(transcripts: string[]): number {
  const text = transcripts.join(' ');
  const sentences = splitSentences(text);
  const words = tokenizeTranscript(text);
  const totalWords = words.length;

  const capitalizedSentences = sentences.filter((sentence) => /^[A-ZÀ-Ý]/.test(sentence.trim())).length;
  const punctuationSentences = sentences.filter((sentence) => /[.!?]$/.test(sentence.trim())).length;
  const pronounVerbMatches = countPronounVerbMatches(text);
  const repeatedTokensPenalty = countImmediateRepetitions(words) * 4;
  const sentenceCoverage = sentences.length > 0 ? ((capitalizedSentences + punctuationSentences) / (sentences.length * 2)) * 100 : 40;
  const agreementCoverage = totalWords > 0 ? Math.min(100, (pronounVerbMatches / Math.max(sentences.length, 1)) * 100) : 40;
  const lengthSupport = clamp(35 + Math.min(totalWords, 80) * 0.5, 35, 75);

  return clamp(
    Math.round(sentenceCoverage * 0.35 + agreementCoverage * 0.35 + lengthSupport * 0.3 - repeatedTokensPenalty),
    0,
    100,
  );
}

function scoreVocabulary(transcripts: string[], context: AssessmentContext): number {
  const text = transcripts.join(' ');
  const words = tokenizeTranscript(text);
  const uniqueWords = new Set(words);
  const totalWords = words.length;
  const diversity = totalWords > 0 ? (uniqueWords.size / totalWords) * 100 : 0;
  const usefulWords = words.filter((word) => word.length >= 4).length;
  const usefulRatio = totalWords > 0 ? (usefulWords / totalWords) * 100 : 0;

  const contextWords = new Set(
    [context.title ?? '', context.description ?? '', ...context.topicTitles]
      .flatMap(tokenizeTranscript)
      .filter((word) => word.length >= 4),
  );
  const contextualMatches = words.filter((word) => contextWords.has(word)).length;
  const contextualScore = contextWords.size > 0 ? Math.min(100, (contextualMatches / Math.max(totalWords, 1)) * 220) : 50;
  const repetitionPenalty = Math.max(0, totalWords - uniqueWords.size * 1.6) * 2;

  return clamp(
    Math.round(diversity * 0.45 + usefulRatio * 0.2 + contextualScore * 0.35 - repetitionPenalty),
    0,
    100,
  );
}

function scoreFluency(transcripts: string[], totalDurationMs: number, uniqueWordCount: number): number {
  const text = transcripts.join(' ');
  const words = tokenizeTranscript(text);
  const totalWords = words.length;
  const minutes = totalDurationMs > 0 ? totalDurationMs / 60000 : null;
  const wpm = minutes && minutes > 0 ? totalWords / minutes : null;
  const lengthComponent = clamp(Math.round(Math.min(totalWords, 80) * 1.1), 20, 88);
  const continuityComponent = wpm == null ? 55 : clamp(Math.round(55 + Math.min(Math.max(wpm - 45, 0), 65) * 0.45), 45, 90);
  const diversityComponent = totalWords > 0 ? clamp(Math.round((uniqueWordCount / totalWords) * 100), 35, 95) : 35;
  const repetitionPenalty = countImmediateRepetitions(words) * 5;
  const fragmentPenalty = countFragmentMarkers(text) * 3;

  return clamp(
    Math.round(lengthComponent * 0.35 + continuityComponent * 0.4 + diversityComponent * 0.25 - repetitionPenalty - fragmentPenalty),
    0,
    100,
  );
}

function normalizeTranscript(transcript: string | null): string {
  return (transcript ?? '').trim();
}

function tokenizeTranscript(text: string): string[] {
  return text
    .toLowerCase()
    .replace(/[^\p{L}\p{N}'’\s.!?,-]/gu, ' ')
    .split(/\s+/)
    .map((word) => word.replace(/^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu, ''))
    .filter((word) => word.length > 0);
}

function splitSentences(text: string): string[] {
  return text
    .split(/(?<=[.!?])\s+/)
    .map((sentence) => sentence.trim())
    .filter((sentence) => sentence.length > 0);
}

function countImmediateRepetitions(words: string[]): number {
  let count = 0;
  for (let i = 1; i < words.length; i += 1) {
    if (words[i] === words[i - 1]) count += 1;
  }
  return count;
}

function countFragmentMarkers(text: string): number {
  const matches = text.match(/\b(um|uh|ah|eh|hmm)\b/gi);
  return matches?.length ?? 0;
}

function countPronounVerbMatches(text: string): number {
  const patterns = [
    /\b(i|you|we|they)\s+(am|are|were|have|like|want|need|work|study|travel|prefer|use|go|think)\b/gi,
    /\b(he|she|it)\s+(is|was|has|likes|wants|needs|works|studies|travels|prefers|uses|goes|thinks)\b/gi,
  ];

  return patterns.reduce((sum, pattern) => sum + (text.match(pattern)?.length ?? 0), 0);
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}