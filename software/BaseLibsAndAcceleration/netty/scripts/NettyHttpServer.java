import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.concurrent.TimeUnit;

import io.netty.bootstrap.ServerBootstrap;
import io.netty.buffer.Unpooled;
import io.netty.channel.Channel;
import io.netty.channel.ChannelFutureListener;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.ChannelInitializer;
import io.netty.channel.MultiThreadIoEventLoopGroup;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.channel.nio.NioIoHandler;
import io.netty.channel.socket.SocketChannel;
import io.netty.channel.socket.nio.NioServerSocketChannel;
import io.netty.handler.codec.http.DefaultFullHttpResponse;
import io.netty.handler.codec.http.FullHttpRequest;
import io.netty.handler.codec.http.HttpMethod;
import io.netty.handler.codec.http.HttpObjectAggregator;
import io.netty.handler.codec.http.HttpResponseStatus;
import io.netty.handler.codec.http.HttpServerCodec;
import io.netty.handler.codec.http.HttpUtil;
import io.netty.util.Version;

public final class NettyHttpServer {
    private static final byte[] PAYLOAD = "0123456789abcdef".repeat(64).getBytes(StandardCharsets.US_ASCII);

    public static void main(String[] args) throws InterruptedException {
        if (args.length == 1 && "--version".equals(args[0])) {
            Map<String, Version> versions = Version.identify();
            String version = versions.get("netty-codec-http").artifactVersion();
            if (versions.size() != 8 || !versions.values().stream().allMatch(v -> v.artifactVersion().equals(version))) {
                throw new IllegalStateException("incomplete or mixed Netty modules: " + versions);
            }
            System.out.println(version);
            return;
        }

        var acceptors = new MultiThreadIoEventLoopGroup(1, NioIoHandler.newFactory());
        var workers = new MultiThreadIoEventLoopGroup(NioIoHandler.newFactory());
        try {
            Channel listener = new ServerBootstrap()
                    .group(acceptors, workers)
                    .channel(NioServerSocketChannel.class)
                    .childHandler(new ChannelInitializer<SocketChannel>() {
                        @Override
                        protected void initChannel(SocketChannel channel) {
                            channel.pipeline().addLast(new HttpServerCodec(),
                                    new HttpObjectAggregator(8192), new PayloadHandler());
                        }
                    })
                    .bind(new InetSocketAddress("127.0.0.1", 8080)).sync().channel();
            Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                listener.close().syncUninterruptibly();
                shutdown(acceptors, workers);
            }, "netty-shutdown"));
            System.out.printf("Netty listening on %s, JVM available processors=%d, NIO workers=%d%n",
                    listener.localAddress(), Runtime.getRuntime().availableProcessors(), workers.executorCount());
            listener.closeFuture().sync();
        } finally {
            shutdown(acceptors, workers);
        }
    }

    private static void shutdown(MultiThreadIoEventLoopGroup acceptors, MultiThreadIoEventLoopGroup workers) {
        var acceptorTermination = acceptors.shutdownGracefully(0, 5, TimeUnit.SECONDS);
        var workerTermination = workers.shutdownGracefully(0, 5, TimeUnit.SECONDS);
        acceptorTermination.syncUninterruptibly();
        workerTermination.syncUninterruptibly();
    }

    private static final class PayloadHandler extends SimpleChannelInboundHandler<FullHttpRequest> {
        @Override
        protected void channelRead0(ChannelHandlerContext context, FullHttpRequest request) {
            boolean found = request.decoderResult().isSuccess()
                    && HttpMethod.GET.equals(request.method()) && "/benchmark/payload".equals(request.uri());
            var response = new DefaultFullHttpResponse(request.protocolVersion(),
                    found ? HttpResponseStatus.OK : HttpResponseStatus.NOT_FOUND,
                    found ? Unpooled.wrappedBuffer(PAYLOAD) : Unpooled.EMPTY_BUFFER);
            HttpUtil.setContentLength(response, response.content().readableBytes());
            boolean keepAlive = HttpUtil.isKeepAlive(request);
            HttpUtil.setKeepAlive(response, keepAlive);
            var written = context.writeAndFlush(response);
            if (!keepAlive) {
                written.addListener(ChannelFutureListener.CLOSE);
            }
        }
    }
}
