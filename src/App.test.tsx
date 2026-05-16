import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import { App } from './App';

describe('App', () => {
  it('renders the starter workflow message', () => {
    render(<App />);

    expect(
      screen.getByRole('heading', {
        name: /PRD-first app development, ready for agent orchestration/i,
      }),
    ).toBeInTheDocument();
  });
});

