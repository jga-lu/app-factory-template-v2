export default async () => {
  return Response.json({
    ok: true,
    service: 'app-factory-template',
  });
};

export const config = {
  path: '/api/health',
};

