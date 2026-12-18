package benchmark;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/payload")
public final class PayloadServlet extends HttpServlet {
    private static final byte[] PAYLOAD = "0123456789abcdef".repeat(64).getBytes(StandardCharsets.US_ASCII);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/octet-stream");
        response.setContentLength(PAYLOAD.length);
        response.getOutputStream().write(PAYLOAD);
    }
}
