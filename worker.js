export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname === "/admin") {
      return Response.redirect(
        new URL("/admin/", url.origin),
        301
      );
    }

    const isAdmin = url.pathname.startsWith("/admin/");

    const response = await env.ASSETS.fetch(request);

    if (response.status !== 404) {
      return response;
    }

    const acceptsHtml = (
      request.headers.get("Accept") || ""
    ).includes("text/html");

    if (!acceptsHtml || !["GET", "HEAD"].includes(request.method)) {
      return response;
    }

    const fallbackUrl = new URL(
      isAdmin ? "/admin/index.html" : "/index.html",
      url.origin
    );

    return env.ASSETS.fetch(
      new Request(fallbackUrl, request)
    );
  }
};
