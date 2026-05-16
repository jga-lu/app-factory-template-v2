import js from '@eslint/js';
import globals from 'globals';
import reactHooks from 'eslint-plugin-react-hooks';
import reactRefresh from 'eslint-plugin-react-refresh';
import tseslint from 'typescript-eslint';

const noServiceRoleInClient = {
  files: ['src/**/*.{ts,tsx,js,jsx}'],
  rules: {
    'no-restricted-syntax': [
      'error',
      {
        selector: "Literal[value=/SERVICE_ROLE/i]",
        message: 'Service-role keys must never appear in client code (src/). Use Netlify functions or Supabase Edge Functions.',
      },
      {
        selector: "Identifier[name=/SERVICE_ROLE/i]",
        message: 'Service-role identifiers must never appear in client code (src/).',
      },
    ],
  },
};

export default tseslint.config(
  { ignores: ['dist', 'node_modules', '.worktrees', '../worktrees'] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    files: ['**/*.{ts,tsx}'],
    languageOptions: {
      ecmaVersion: 2022,
      globals: { ...globals.browser, ...globals.node },
    },
    plugins: {
      'react-hooks': reactHooks,
      'react-refresh': reactRefresh,
    },
    rules: {
      ...reactHooks.configs.recommended.rules,
      'react-refresh/only-export-components': ['warn', { allowConstantExport: true }],
    },
  },
  noServiceRoleInClient,
);
