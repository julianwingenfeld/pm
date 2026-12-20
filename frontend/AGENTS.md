# Frontend

A Next.js Kanban demo that runs only in the browser. All state lives in React memory and is lost on reload. There is no backend, auth, or AI integration yet.

## Stack

- Next.js 16 (App Router), React 19, TypeScript
- Tailwind CSS 4 (via `@tailwindcss/postcss`), with theme colors as CSS variables in `src/app/globals.css`
- `@dnd-kit/core` + `@dnd-kit/sortable` for drag and drop
- `clsx` for conditional class names
- Fonts: Space Grotesk (display, `.font-display`) and Manrope (body), loaded with `next/font/google` in `src/app/layout.tsx`

## Structure

- `src/app/layout.tsx` - root layout, fonts, metadata ("Kanban Studio")
- `src/app/page.tsx` - renders `<KanbanBoard />` at `/`
- `src/app/globals.css` - Tailwind import and color variables (`--accent-yellow`, `--primary-blue`, `--secondary-purple`, `--navy-dark`, `--gray-text`, `--surface`, `--stroke`, `--shadow`)
- `src/lib/kanban.ts` - data model and pure logic
  - Types: `Card { id, title, details }`, `Column { id, title, cardIds }`, `BoardData { columns, cards }` (cards keyed by id; columns hold card order)
  - `initialData` - 5 columns (Backlog, Discovery, In Progress, Review, Done) and 8 sample cards
  - `moveCard(columns, activeId, overId)` - reorders within a column or moves between columns; `overId` can be a card id or a column id
  - `createId(prefix)` - random id generator
- `src/components/KanbanBoard.tsx` - client component that owns the `BoardData` state, `DndContext`, `DragOverlay`, and handlers for rename column, add card, delete card, and drag end
- `src/components/KanbanColumn.tsx` - droppable column with an editable title input (`aria-label="Column title"`), a `SortableContext` of cards, an empty-state placeholder, and `NewCardForm`
- `src/components/KanbanCard.tsx` - sortable card showing title and details, plus a "Remove" button (`aria-label="Delete <title>"`)
- `src/components/KanbanCardPreview.tsx` - card shown in the drag overlay
- `src/components/NewCardForm.tsx` - toggleable form for title (required) and details

Test ids: columns use `data-testid="column-<columnId>"` and cards use `data-testid="card-<cardId>"`.

## Current limitations

- No card editing (cards can only be added and removed)
- No persistence, login, or API calls
- `next.config.ts` is empty (no static export configured yet)

## Testing

- Unit tests: Vitest + Testing Library in jsdom (`vitest.config.ts`, setup in `src/test/setup.ts`). Files: `src/lib/kanban.test.ts`, `src/components/KanbanBoard.test.tsx`
- E2E tests: Playwright (`playwright.config.ts`, `tests/kanban.spec.ts`). Starts `npm run dev` on `127.0.0.1:3000`

## Commands

- `npm run dev` - dev server
- `npm run build` - production build
- `npm run lint` - ESLint
- `npm run test:unit` - Vitest
- `npm run test:e2e` - Playwright
- `npm run test:all` - both
