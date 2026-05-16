import { getStackSummary } from './lib/stackSummary';

export function App() {
  const stack = getStackSummary();

  return (
    <main className="app-shell">
      <section className="panel">
        <p className="eyebrow">App Factory Starter</p>
        <h1>PRD-first app development, ready for agent orchestration.</h1>
        <p className="intro">
          Start with the PRD, convert it into GitHub issues, implement test-first,
          and use human validation only where product judgment matters.
        </p>

        <dl className="stack-list" aria-label="Default stack">
          {stack.map((item) => (
            <div key={item.label}>
              <dt>{item.label}</dt>
              <dd>{item.value}</dd>
            </div>
          ))}
        </dl>
      </section>
    </main>
  );
}

