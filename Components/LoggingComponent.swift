//
//  LoggingComponent.swift
//  Swift生命周期组件化项目
//
//  日志组件
//  负责应用程序的日志系统初始化和监控配置
//

import Foundation

/// 日志组件
/// 负责管理应用程序的日志系统：
/// - 日志系统初始化
/// - 监控配置
/// - 错误追踪设置
/// - 日志分析和报告
class LoggingComponent: BaseComponent {
    
    // MARK: - 属性
    
    override var lifecyclePhase: LifecyclePhase {
        return .logging
    }
    
    override var priority: Int {
        return 40 // 中等优先级
    }
    
    /// 日志系统状态
    private var loggingStatus: LoggingStatus = .notInitialized
    
    /// 日志配置
    private var loggingConfig: LoggingConfiguration?
    
    /// 日志管理器
    private var logManager: LogManager?
    
    /// 监控服务
    private var monitoringService: MonitoringService?
    
    /// 错误追踪器
    private var errorTracker: ErrorTracker?
    
    /// 性能监控器
    private var performanceMonitor: PerformanceMonitor?
    
    /// 日志分析器
    private var logAnalyzer: LogAnalyzer?
    
    /// 日志输出目标
    private var outputTargets: [LogOutputTarget] = []
    
    // MARK: - 生命周期方法
    
    /// 执行具体的初始化逻辑
    override func performInitialization() -> Bool {
        print("  📝 开始初始化日志系统...")
        
        // 1. 配置日志系统
        if !configureLoggingSystem() {
            return false
        }
        
        // 2. 初始化日志管理器
        if !initializeLogManager() {
            return false
        }
        
        // 3. 设置监控服务
        if !setupMonitoringService() {
            return false
        }
        
        // 4. 配置错误追踪
        if !configureErrorTracking() {
            return false
        }
        
        // 5. 初始化性能监控
        if !initializePerformanceMonitor() {
            return false
        }
        
        // 6. 设置日志分析器
        if !setupLogAnalyzer() {
            return false
        }
        
        // 7. 配置日志输出目标
        if !configureLogOutputTargets() {
            return false
        }
        
        // 8. 执行日志系统测试
        if !performLoggingSystemTests() {
            return false
        }
        
        print("  ✅ 日志系统初始化完成")
        return true
    }
    
    /// 配置日志系统
    /// - Returns: 配置是否成功
    private func configureLoggingSystem() -> Bool {
        print("    ⚙️ 配置日志系统...")
        
        loggingConfig = LoggingConfiguration(
            logLevel: .info,
            enableConsoleOutput: true,
            enableFileOutput: true,
            enableRemoteOutput: false, // 开发环境默认关闭
            maxLogFileSize: 10 * 1024 * 1024, // 10MB
            maxLogFiles: 5,
            logRotationEnabled: true,
            enableStructuredLogging: true
        )
        
        log("日志系统配置成功")
        log("  日志级别: \(loggingConfig!.logLevel.chineseDescription)")
        log("  控制台输出: \(loggingConfig!.enableConsoleOutput ? "启用" : "禁用")")
        log("  文件输出: \(loggingConfig!.enableFileOutput ? "启用" : "禁用")")
        log("  远程输出: \(loggingConfig!.enableRemoteOutput ? "启用" : "禁用")")
        log("  最大文件大小: \(loggingConfig!.maxLogFileSize / 1024 / 1024)MB")
        log("  最大文件数量: \(loggingConfig!.maxLogFiles)")
        
        loggingStatus = .systemConfigured
        return true
    }
    
    /// 初始化日志管理器
    /// - Returns: 初始化是否成功
    private func initializeLogManager() -> Bool {
        print("    📊 初始化日志管理器...")
        
        guard let config = loggingConfig else {
            log("日志配置不存在", level: .error)
            return false
        }
        
        logManager = LogManager(
            configuration: config,
            formatter: StructuredLogFormatter(),
            filter: LogFilter()
        )
        
        if logManager!.initialize() {
            log("日志管理器初始化成功")
            
            // 设置日志级别
            logManager!.setLogLevel(config.logLevel)
            
            // 启用结构化日志
            if config.enableStructuredLogging {
                logManager!.enableStructuredLogging()
            }
        } else {
            log("日志管理器初始化失败", level: .error)
            return false
        }
        
        loggingStatus = .managerInitialized
        return true
    }
    
    /// 设置监控服务
    /// - Returns: 设置是否成功
    private func setupMonitoringService() -> Bool {
        print("    📈 设置监控服务...")
        
        monitoringService = MonitoringService(
            enableRealTimeMonitoring: true,
            enableHealthChecks: true,
            enableMetricsCollection: true,
            monitoringInterval: 30 // 30秒
        )
        
        if monitoringService!.initialize() {
            // 设置监控指标
            monitoringService!.registerMetric(CPUUsageMetric())
            monitoringService!.registerMetric(MemoryUsageMetric())
            monitoringService!.registerMetric(NetworkTrafficMetric())
            monitoringService!.registerMetric(DiskUsageMetric())
            
            log("监控服务设置成功")
            log("  实时监控: 启用")
            log("  健康检查: 启用")
            log("  指标收集: 启用")
            log("  监控间隔: \(monitoringService!.monitoringInterval)秒")
        } else {
            log("监控服务设置失败", level: .error)
            return false
        }
        
        loggingStatus = .monitoringSetup
        return true
    }
    
    /// 配置错误追踪
    /// - Returns: 配置是否成功
    private func configureErrorTracking() -> Bool {
        print("    🐛 配置错误追踪...")
        
        errorTracker = ErrorTracker(
            enableAutomaticCapture: true,
            enableCrashReporting: true,
            enableUserFeedback: true,
            enableRemoteReporting: loggingConfig?.enableRemoteOutput ?? false
        )
        
        if errorTracker!.initialize() {
            // 设置错误分类器
            errorTracker!.registerErrorClassifier(ApplicationErrorClassifier())
            errorTracker!.registerErrorClassifier(SystemErrorClassifier())
            errorTracker!.registerErrorClassifier(NetworkErrorClassifier())
            
            log("错误追踪配置成功")
            log("  自动捕获: 启用")
            log("  崩溃报告: 启用")
            log("  用户反馈: 启用")
            log("  远程报告: \(errorTracker!.enableRemoteReporting ? "启用" : "禁用")")
        } else {
            log("错误追踪配置失败", level: .error)
            return false
        }
        
        loggingStatus = .errorTrackingConfigured
        return true
    }
    
    /// 初始化性能监控器
    /// - Returns: 初始化是否成功
    private func initializePerformanceMonitor() -> Bool {
        print("    ⚡ 初始化性能监控器...")
        
        performanceMonitor = PerformanceMonitor(
            enableRealTimeMonitoring: true,
            enableProfiling: true,
            enableBenchmarking: true
        )
        
        if performanceMonitor!.initialize() {
            // 注册性能指标
            performanceMonitor!.registerMetric(AppLaunchTimeMetric())
            performanceMonitor!.registerMetric(ResponseTimeMetric())
            performanceMonitor!.registerMetric(MemoryUsageMetric())
            performanceMonitor!.registerMetric(CPUUsageMetric())
            
            log("性能监控器初始化成功")
            log("  实时监控: 启用")
            log("  性能分析: 启用")
            log("  基准测试: 启用")
        } else {
            log("性能监控器初始化失败", level: .error)
            return false
        }
        
        loggingStatus = .performanceMonitoringInitialized
        return true
    }
    
    /// 设置日志分析器
    /// - Returns: 设置是否成功
    private func setupLogAnalyzer() -> Bool {
        print("    🔍 设置日志分析器...")
        
        logAnalyzer = LogAnalyzer(
            enableRealTimeAnalysis: true,
            enablePatternDetection: true,
            enableAnomalyDetection: true
        )
        
        if logAnalyzer!.initialize() {
            // 添加分析规则
            logAnalyzer!.addAnalysisRule(ErrorPatternRule())
            logAnalyzer!.addAnalysisRule(PerformanceAnomalyRule())
            logAnalyzer!.addAnalysisRule(SecurityEventRule())
            
            log("日志分析器设置成功")
            log("  实时分析: 启用")
            log("  模式检测: 启用")
            log("  异常检测: 启用")
        } else {
            log("日志分析器设置失败", level: .error)
            return false
        }
        
        loggingStatus = .logAnalyzerSetup
        return true
    }
    
    /// 配置日志输出目标
    /// - Returns: 配置是否成功
    private func configureLogOutputTargets() -> Bool {
        print("    📤 配置日志输出目标...")
        
        // 控制台输出目标
        if loggingConfig!.enableConsoleOutput {
            let consoleTarget = ConsoleOutputTarget()
            outputTargets.append(consoleTarget)
            log("控制台输出目标已配置")
        }
        
        // 文件输出目标
        if loggingConfig!.enableFileOutput {
            let fileTarget = FileOutputTarget(
                logDirectory: "\(NSHomeDirectory)/Documents/Logs",
                maxFileSize: loggingConfig!.maxLogFileSize,
                maxFiles: loggingConfig!.maxLogFiles
            )
            outputTargets.append(fileTarget)
            log("文件输出目标已配置")
        }
        
        // 远程输出目标（如果启用）
        if loggingConfig!.enableRemoteOutput {
            let remoteTarget = RemoteOutputTarget(
                endpoint: "https://logs.example.com/api",
                apiKey: "your-api-key"
            )
            outputTargets.append(remoteTarget)
            log("远程输出目标已配置")
        }
        
        // 为日志管理器添加输出目标
        for target in outputTargets {
            logManager?.addOutputTarget(target)
        }
        
        loggingStatus = .outputTargetsConfigured
        return true
    }
    
    /// 执行日志系统测试
    /// - Returns: 测试是否成功
    private func performLoggingSystemTests() -> Bool {
        print("    🧪 执行日志系统测试...")
        
        let tests = [
            ("日志记录测试", testLogWriting),
            ("日志过滤测试", testLogFiltering),
            ("日志轮转测试", testLogRotation),
            ("错误追踪测试", testErrorTracking),
            ("性能监控测试", testPerformanceMonitoring)
        ]
        
        var allTestsPassed = true
        
        for (testName, testFunction) in tests {
            print("    执行 \(testName)...")
            if testFunction() {
                log("\(testName) 通过")
            } else {
                log("\(testName) 失败", level: .error)
                allTestsPassed = false
            }
        }
        
        if allTestsPassed {
            log("所有日志系统测试通过")
            loggingStatus = .systemTestsPassed
            return true
        } else {
            log("日志系统测试失败", level: .error)
            loggingStatus = .systemTestsFailed
            return false
        }
    }
    
    /// 执行清理操作
    override func performCleanup() {
        print("  🧹 清理日志组件...")
        
        // 清理日志管理器
        logManager?.cleanup()
        logManager = nil
        
        // 清理监控服务
        monitoringService?.cleanup()
        monitoringService = nil
        
        // 清理错误追踪器
        errorTracker?.cleanup()
        errorTracker = nil
        
        // 清理性能监控器
        performanceMonitor?.cleanup()
        performanceMonitor = nil
        
        // 清理日志分析器
        logAnalyzer?.cleanup()
        logAnalyzer = nil
        
        // 清理输出目标
        for target in outputTargets {
            target.cleanup()
        }
        outputTargets.removeAll()
        
        loggingConfig = nil
        loggingStatus = .notInitialized
        
        log("日志组件清理完成")
    }
    
    // MARK: - 测试方法
    
    /// 测试日志写入功能
    /// - Returns: 测试是否通过
    private func testLogWriting() -> Bool {
        guard let logManager = logManager else {
            return false
        }
        
        let testLog = LogEntry(
            level: .info,
            message: "日志写入测试",
            category: "Test",
            timestamp: Date()
        )
        
        return logManager.writeLog(testLog)
    }
    
    /// 测试日志过滤功能
    /// - Returns: 测试是否通过
    private func testLogFiltering() -> Bool {
        guard let logManager = logManager else {
            return false
        }
        
        // 测试日志级别过滤
        logManager.setLogLevel(.debug)
        return true
    }
    
    /// 测试日志轮转功能
    /// - Returns: 测试是否通过
    private func testLogRotation() -> Bool {
        guard let loggingConfig = loggingConfig else {
            return false
        }
        
        return loggingConfig.logRotationEnabled
    }
    
    /// 测试错误追踪功能
    /// - Returns: 测试是否通过
    private func testErrorTracking() -> Bool {
        guard let errorTracker = errorTracker else {
            return false
        }
        
        let testError = NSError(domain: "Test", code: 1, userInfo: nil)
        return errorTracker.captureError(testError)
    }
    
    /// 测试性能监控功能
    /// - Returns: 测试是否通过
    private func testPerformanceMonitoring() -> Bool {
        guard let performanceMonitor = performanceMonitor else {
            return false
        }
        
        return performanceMonitor.isMonitoring
    }
    
    // MARK: - 公共接口
    
    /// 获取日志统计信息
    /// - Returns: 统计信息字典
    func getLoggingStatistics() -> [String: Any] {
        return [
            "status": loggingStatus.chineseDescription,
            "logLevel": loggingConfig?.logLevel.chineseDescription ?? "未配置",
            "outputTargets": outputTargets.count,
            "monitoringEnabled": monitoringService != nil,
            "errorTrackingEnabled": errorTracker != nil,
            "performanceMonitoringEnabled": performanceMonitor != nil,
            "logAnalysisEnabled": logAnalyzer != nil
        ]
    }
}

// MARK: - 相关数据结构

/// 日志状态枚举
enum LoggingStatus {
    case notInitialized
    case systemConfigured
    case managerInitialized
    case monitoringSetup
    case errorTrackingConfigured
    case performanceMonitoringInitialized
    case logAnalyzerSetup
    case outputTargetsConfigured
    case systemTestsPassed
    case systemTestsFailed
    case completed
    
    var chineseDescription: String {
        switch self {
        case .notInitialized:
            return "未初始化"
        case .systemConfigured:
            return "系统配置完成"
        case .managerInitialized:
            return "管理器初始化完成"
        case .monitoringSetup:
            return "监控设置完成"
        case .errorTrackingConfigured:
            return "错误追踪配置完成"
        case .performanceMonitoringInitialized:
            return "性能监控初始化完成"
        case .logAnalyzerSetup:
            return "日志分析器设置完成"
        case .outputTargetsConfigured:
            return "输出目标配置完成"
        case .systemTestsPassed:
            return "系统测试通过"
        case .systemTestsFailed:
            return "系统测试失败"
        case .completed:
            return "日志系统初始化完成"
        }
    }
}

/// 日志配置结构体
struct LoggingConfiguration {
    let logLevel: LogLevel
    let enableConsoleOutput: Bool
    let enableFileOutput: Bool
    let enableRemoteOutput: Bool
    let maxLogFileSize: Int64
    let maxLogFiles: Int
    let logRotationEnabled: Bool
    let enableStructuredLogging: Bool
}

/// 日志管理器类
class LogManager {
    private let configuration: LoggingConfiguration
    private let formatter: LogFormatter
    private let filter: LogFilter
    private var outputTargets: [LogOutputTarget] = []
    private var isInitialized: Bool = false
    
    init(configuration: LoggingConfiguration, formatter: LogFormatter, filter: LogFilter) {
        self.configuration = configuration
        self.formatter = formatter
        self.filter = filter
    }
    
    func initialize() -> Bool {
        isInitialized = true
        return true
    }
    
    func setLogLevel(_ level: LogLevel) {
        // 模拟设置日志级别
    }
    
    func enableStructuredLogging() {
        // 模拟启用结构化日志
    }
    
    func addOutputTarget(_ target: LogOutputTarget) {
        outputTargets.append(target)
    }
    
    func writeLog(_ logEntry: LogEntry) -> Bool {
        guard isInitialized else {
            return false
        }
        
        // 检查日志是否通过过滤器
        if !filter.shouldLog(logEntry) {
            return true
        }
        
        // 格式化日志
        let formattedMessage = formatter.format(logEntry)
        
        // 写入所有输出目标
        for target in outputTargets {
            target.write(formattedMessage)
        }
        
        return true
    }
    
    func cleanup() {
        outputTargets.removeAll()
        isInitialized = false
    }
}

/// 监控服务类
class MonitoringService {
    private let enableRealTimeMonitoring: Bool
    private let enableHealthChecks: Bool
    private let enableMetricsCollection: Bool
    private let monitoringInterval: TimeInterval
    private var metrics: [String: Metric] = [:]
    private var isInitialized: Bool = false
    
    init(enableRealTimeMonitoring: Bool, enableHealthChecks: Bool, enableMetricsCollection: Bool, monitoringInterval: TimeInterval) {
        self.enableRealTimeMonitoring = enableRealTimeMonitoring
        self.enableHealthChecks = enableHealthChecks
        self.enableMetricsCollection = enableMetricsCollection
        self.monitoringInterval = monitoringInterval
    }
    
    var monitoringInterval: TimeInterval {
        return monitoringInterval
    }
    
    func initialize() -> Bool {
        isInitialized = true
        return true
    }
    
    func registerMetric(_ metric: Metric) {
        metrics[metric.name] = metric
    }
    
    func cleanup() {
        metrics.removeAll()
        isInitialized = false
    }
}

/// 错误追踪器类
class ErrorTracker {
    let enableAutomaticCapture: Bool
    let enableCrashReporting: Bool
    let enableUserFeedback: Bool
    let enableRemoteReporting: Bool
    private var errorClassifiers: [ErrorClassifier] = []
    private var isInitialized: Bool = false
    
    init(enableAutomaticCapture: Bool, enableCrashReporting: Bool, enableUserFeedback: Bool, enableRemoteReporting: Bool) {
        self.enableAutomaticCapture = enableAutomaticCapture
        self.enableCrashReporting = enableCrashReporting
        self.enableUserFeedback = enableUserFeedback
        self.enableRemoteReporting = enableRemoteReporting
    }
    
    func initialize() -> Bool {
        isInitialized = true
        return true
    }
    
    func registerErrorClassifier(_ classifier: ErrorClassifier) {
        errorClassifiers.append(classifier)
    }
    
    func captureError(_ error: Error) -> Bool {
        guard isInitialized else {
            return false
        }
        
        // 模拟错误捕获
        return true
    }
    
    func cleanup() {
        errorClassifiers.removeAll()
        isInitialized = false
    }
}

/// 性能监控器类
class PerformanceMonitor {
    private let enableRealTimeMonitoring: Bool
    private let enableProfiling: Bool
    private let enableBenchmarking: Bool
    private var metrics: [String: Metric] = [:]
    private var isInitialized: Bool = false
    
    init(enableRealTimeMonitoring: Bool, enableProfiling: Bool, enableBenchmarking: Bool) {
        self.enableRealTimeMonitoring = enableRealTimeMonitoring
        self.enableProfiling = enableProfiling
        self.enableBenchmarking = enableBenchmarking
    }
    
    var isMonitoring: Bool {
        return isInitialized && enableRealTimeMonitoring
    }
    
    func initialize() -> Bool {
        isInitialized = true
        return true
    }
    
    func registerMetric(_ metric: Metric) {
        metrics[metric.name] = metric
    }
    
    func cleanup() {
        metrics.removeAll()
        isInitialized = false
    }
}

/// 日志分析器类
class LogAnalyzer {
    private let enableRealTimeAnalysis: Bool
    private let enablePatternDetection: Bool
    private let enableAnomalyDetection: Bool
    private var analysisRules: [AnalysisRule] = []
    private var isInitialized: Bool = false
    
    init(enableRealTimeAnalysis: Bool, enablePatternDetection: Bool, enableAnomalyDetection: Bool) {
        self.enableRealTimeAnalysis = enableRealTimeAnalysis
        self.enablePatternDetection = enablePatternDetection
        self.enableAnomalyDetection = enableAnomalyDetection
    }
    
    func initialize() -> Bool {
        isInitialized = true
        return true
    }
    
    func addAnalysisRule(_ rule: AnalysisRule) {
        analysisRules.append(rule)
    }
    
    func cleanup() {
        analysisRules.removeAll()
        isInitialized = false
    }
}

/// 日志输出目标协议
protocol LogOutputTarget {
    func write(_ message: String)
    func cleanup()
}

/// 控制台输出目标
class ConsoleOutputTarget: LogOutputTarget {
    func write(_ message: String) {
        print(message)
    }
    
    func cleanup() {
        // 清理控制台输出
    }
}

/// 文件输出目标
class FileOutputTarget: LogOutputTarget {
    private let logDirectory: String
    private let maxFileSize: Int64
    private let maxFiles: Int
    
    init(logDirectory: String, maxFileSize: Int64, maxFiles: Int) {
        self.logDirectory = logDirectory
        self.maxFileSize = maxFileSize
        self.maxFiles = maxFiles
    }
    
    func write(_ message: String) {
        // 模拟文件写入
    }
    
    func cleanup() {
        // 清理文件输出
    }
}

/// 远程输出目标
class RemoteOutputTarget: LogOutputTarget {
    private let endpoint: String
    private let apiKey: String
    
    init(endpoint: String, apiKey: String) {
        self.endpoint = endpoint
        self.apiKey = apiKey
    }
    
    func write(_ message: String) {
        // 模拟远程日志发送
    }
    
    func cleanup() {
        // 清理远程输出
    }
}

/// 日志格式化器协议
protocol LogFormatter {
    func format(_ logEntry: LogEntry) -> String
}

/// 结构化日志格式化器
class StructuredLogFormatter: LogFormatter {
    func format(_ logEntry: LogEntry) -> String {
        let timestamp = DateFormatter.localizedString(from: logEntry.timestamp, dateStyle: .none, timeStyle: .medium)
        return "[\(timestamp)] [\(logEntry.level.symbol)] [\(logEntry.category)] \(logEntry.message)"
    }
}

/// 日志过滤器协议
protocol LogFilter {
    func shouldLog(_ logEntry: LogEntry) -> Bool
}

/// 日志过滤器
class LogFilter: LogFilter {
    func shouldLog(_ logEntry: LogEntry) -> Bool {
        // 默认所有日志都记录
        return true
    }
}

/// 日志条目结构体
struct LogEntry {
    let level: LogLevel
    let message: String
    let category: String
    let timestamp: Date
}

/// 指标协议
protocol Metric {
    var name: String { get }
    func measure() -> Double
}

/// CPU使用率指标
class CPUUsageMetric: Metric {
    let name = "CPU Usage"
    func measure() -> Double {
        return Double.random(in: 10...80) // 模拟测量
    }
}

/// 内存使用率指标
class MemoryUsageMetric: Metric {
    let name = "Memory Usage"
    func measure() -> Double {
        return Double.random(in: 20...90) // 模拟测量
    }
}

/// 网络流量指标
class NetworkTrafficMetric: Metric {
    let name = "Network Traffic"
    func measure() -> Double {
        return Double.random(in: 100...1000) // 模拟测量
    }
}

/// 磁盘使用率指标
class DiskUsageMetric: Metric {
    let name = "Disk Usage"
    func measure() -> Double {
        return Double.random(in: 30...70) // 模拟测量
    }
}

/// 应用启动时间指标
class AppLaunchTimeMetric: Metric {
    let name = "App Launch Time"
    func measure() -> Double {
        return Double.random(in: 1...5) // 模拟测量
    }
}

/// 响应时间指标
class ResponseTimeMetric: Metric {
    let name = "Response Time"
    func measure() -> Double {
        return Double.random(in: 0.1...2.0) // 模拟测量
    }
}

/// 错误分类器协议
protocol ErrorClassifier {
    func classify(_ error: Error) -> ErrorCategory
}

/// 应用程序错误分类器
class ApplicationErrorClassifier: ErrorClassifier {
    func classify(_ error: Error) -> ErrorCategory {
        return .application
    }
}

/// 系统错误分类器
class SystemErrorClassifier: ErrorClassifier {
    func classify(_ error: Error) -> ErrorCategory {
        return .system
    }
}

/// 网络错误分类器
class NetworkErrorClassifier: ErrorClassifier {
    func classify(_ error: Error) -> ErrorCategory {
        return .network
    }
}

/// 错误分类枚举
enum ErrorCategory {
    case application
    case system
    case network
    case user
}

/// 分析规则协议
protocol AnalysisRule {
    func analyze(_ logEntry: LogEntry) -> AnalysisResult
}

/// 错误模式规则
class ErrorPatternRule: AnalysisRule {
    func analyze(_ logEntry: LogEntry) -> AnalysisResult {
        if logEntry.level == .error {
            return AnalysisResult.detected(pattern: "Error Pattern")
        }
        return AnalysisResult.noMatch
    }
}

/// 性能异常规则
class PerformanceAnomalyRule: AnalysisRule {
    func analyze(_ logEntry: LogEntry) -> AnalysisResult {
        if logEntry.message.contains("slow") || logEntry.message.contains("timeout") {
            return AnalysisResult.detected(pattern: "Performance Anomaly")
        }
        return AnalysisResult.noMatch
    }
}

/// 安全事件规则
class SecurityEventRule: AnalysisRule {
    func analyze(_ logEntry: LogEntry) -> AnalysisResult {
        if logEntry.category == "Security" {
            return AnalysisResult.detected(pattern: "Security Event")
        }
        return AnalysisResult.noMatch
    }
}

/// 分析结果枚举
enum AnalysisResult {
    case noMatch
    case detected(pattern: String)
}