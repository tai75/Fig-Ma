const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(express.json());
app.use(cors());

const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
};

const dbName = process.env.DB_NAME || 'app_dart';
const PORT = Number(process.env.PORT || 3000);
const aiProvider = String(process.env.AI_PROVIDER || 'openai').toLowerCase();
const openAiApiKey = String(process.env.OPENAI_API_KEY || '').trim();
const openAiModel = String(process.env.OPENAI_MODEL || 'gpt-4o-mini').trim();
const aiAutoStatusEnabled = String(
    process.env.AI_AUTO_STATUS_ENABLED || (openAiApiKey ? 'true' : 'false')
).toLowerCase() === 'true';

let pool;
let jobsSchemaMode = 'simple';

function parseUserIdFromAuthorization(authHeader) {
    if (!authHeader || typeof authHeader !== 'string') {
        return null;
    }

    const parts = authHeader.split(' ');
    if (parts.length !== 2 || parts[0] !== 'Bearer') {
        return null;
    }

    const token = parts[1];
    const match = /^token_(\d+)_\d+$/.exec(token);
    if (!match) {
        return null;
    }

    return Number(match[1]);
}

function buildProfileCompleteness(user) {
    const fields = [
        user.full_name,
        user.email,
        user.phone,
        user.address,
        user.bio,
        user.resume_url,
    ];

    const filled = fields.filter((value) => value != null && String(value).trim() !== '').length;
    return Math.round((filled / fields.length) * 100);
}

function buildAutoRecruiterReply(inputText, companyName) {
    const text = String(inputText || '').toLowerCase();

    if (text.includes('portfolio') || text.includes('cv') || text.includes('hồ sơ')) {
        return `Cảm ơn bạn đã chia sẻ hồ sơ. ${companyName} sẽ review và phản hồi sớm trong 24h.`;
    }

    if (text.includes('lương') || text.includes('salary')) {
        return `Về mức lương, ${companyName} sẽ trao đổi chi tiết ở vòng phỏng vấn để phù hợp với kinh nghiệm của bạn.`;
    }

    if (text.includes('phỏng vấn') || text.includes('interview')) {
        return `Bạn giúp xác nhận khung giờ rảnh trong tuần này để ${companyName} sắp lịch phỏng vấn nhé.`;
    }

    return `Cảm ơn bạn đã nhắn tin. ${companyName} đã nhận được thông tin và sẽ phản hồi sớm.`;
}

function buildApplicationStatusLabel(status) {
    switch (String(status || '').toLowerCase()) {
        case 'pending':
        case 'submitted':
            return 'Đã gửi';
        case 'reviewing':
            return 'Đang xem xét';
        case 'interview':
            return 'Phỏng vấn';
        case 'offered':
            return 'Đề nghị nhận việc';
        case 'accepted':
            return 'Trúng tuyển';
        case 'rejected':
            return 'Bị từ chối';
        case 'withdrawn':
            return 'Đã rút đơn';
        default:
            return 'Không rõ';
    }
}

function buildApplicationStatusDescription(status, companyName) {
    switch (String(status || '').toLowerCase()) {
        case 'pending':
        case 'submitted':
            return `Đơn của bạn đã được gửi tới ${companyName}.`;
        case 'reviewing':
            return `Bộ phận tuyển dụng của ${companyName} đang xem xét hồ sơ.`;
        case 'interview':
            return `Bạn đã được mời phỏng vấn với ${companyName}.`;
        case 'offered':
            return `Bạn nhận được lời đề nghị làm việc từ ${companyName}.`;
        case 'accepted':
            return `Bạn đã trúng tuyển tại ${companyName}.`;
        case 'rejected':
            return `Hồ sơ của bạn chưa phù hợp với ${companyName}.`;
        case 'withdrawn':
            return `Bạn đã rút đơn khỏi ${companyName}.`;
        default:
            return `Trạng thái ứng tuyển tại ${companyName}.`;
    }
}

function buildApplicationTimelineRows(application, historyRows) {
    const companyName = String(application.company_name || '').trim();
    const currentStatus = String(application.status || 'pending').toLowerCase();
    const hasHistory = Array.isArray(historyRows) && historyRows.length > 0;

    if (hasHistory) {
        return historyRows.map((row) => {
            const status = String(row.new_status || '').toLowerCase();
            const timestamp = row.changed_at || application.applied_at;
            return {
                status,
                title: buildApplicationStatusLabel(status),
                description: row.note_text || buildApplicationStatusDescription(status, companyName),
                timestamp,
                completed: true,
            };
        });
    }

    return [
        {
            status: currentStatus,
            title: buildApplicationStatusLabel(currentStatus),
            description: buildApplicationStatusDescription(currentStatus, companyName),
            timestamp: application.applied_at,
            completed: true,
        },
    ];
}

function normalizeApplicationStatus(status) {
    switch (String(status || '').toLowerCase()) {
        case 'submitted':
            return 'pending';
        case 'pending':
        case 'reviewing':
        case 'interview':
        case 'offered':
        case 'accepted':
        case 'rejected':
        case 'withdrawn':
            return String(status).toLowerCase();
        default:
            return 'pending';
    }
}

function getApplicationStatusRank(status) {
    switch (normalizeApplicationStatus(status)) {
        case 'pending':
            return 1;
        case 'reviewing':
            return 2;
        case 'interview':
            return 3;
        case 'offered':
            return 4;
        case 'accepted':
        case 'rejected':
        case 'withdrawn':
            return 5;
        default:
            return 1;
    }
}

function buildAutoApplicationNote(newStatus, trigger) {
    const reason = String(trigger || '').trim();
    switch (normalizeApplicationStatus(newStatus)) {
        case 'reviewing':
            return reason ? `Tự động chuyển sang xem xét: ${reason}` : 'Tự động chuyển sang xem xét';
        case 'interview':
            return reason ? `Tự động chuyển sang phỏng vấn: ${reason}` : 'Tự động chuyển sang phỏng vấn';
        case 'offered':
            return reason ? `Tự động chuyển sang đề nghị nhận việc: ${reason}` : 'Tự động chuyển sang đề nghị nhận việc';
        case 'accepted':
            return reason ? `Tự động xác nhận trúng tuyển: ${reason}` : 'Tự động xác nhận trúng tuyển';
        case 'rejected':
            return reason ? `Tự động đánh dấu bị từ chối: ${reason}` : 'Tự động đánh dấu bị từ chối';
        default:
            return reason ? `Tự động cập nhật: ${reason}` : 'Tự động cập nhật trạng thái';
    }
}

function extractAutoStatusFromMessage(messageText) {
    const text = String(messageText || '').toLowerCase();
    if (!text) {
        return null;
    }

    const rejectedKeywords = ['không phù hợp', 'từ chối', 'rejected', 'không được chọn', 'không may mắn'];
    const acceptedKeywords = ['chúc mừng', 'trúng tuyển', 'welcome aboard', 'được nhận', 'đã chọn bạn'];
    const offeredKeywords = ['đề nghị', 'offer', 'offer letter', 'đi làm', 'nhận việc'];
    const interviewKeywords = ['phỏng vấn', 'interview', 'sắp lịch', 'lịch phỏng vấn', 'xác nhận khung giờ'];

    if (rejectedKeywords.some((keyword) => text.includes(keyword))) {
        return 'rejected';
    }

    if (acceptedKeywords.some((keyword) => text.includes(keyword))) {
        return 'accepted';
    }

    if (offeredKeywords.some((keyword) => text.includes(keyword))) {
        return 'offered';
    }

    if (interviewKeywords.some((keyword) => text.includes(keyword))) {
        return 'interview';
    }

    return null;
}

function normalizeInsightStatus(status) {
    const normalized = normalizeApplicationStatus(status);
    if (normalized === 'submitted') {
        return 'pending';
    }
    return normalized;
}

function parseAssistantJson(content) {
    const text = String(content || '').trim();
    if (!text) {
        return null;
    }

    const fencedMatch = text.match(/```(?:json)?\s*([\s\S]*?)```/i);
    const jsonText = fencedMatch ? fencedMatch[1].trim() : text;

    try {
        const parsed = JSON.parse(jsonText);
        return parsed && typeof parsed === 'object' ? parsed : null;
    } catch (_) {
        const objectMatch = text.match(/\{[\s\S]*\}/);
        if (!objectMatch) {
            return null;
        }

        try {
            const parsed = JSON.parse(objectMatch[0]);
            return parsed && typeof parsed === 'object' ? parsed : null;
        } catch (_) {
            return null;
        }
    }
}

function truncateText(text, maxLength = 320) {
    const value = String(text || '').trim();
    if (value.length <= maxLength) {
        return value;
    }
    return `${value.slice(0, maxLength - 1)}…`;
}

function collectInterviewSignals(messages, historyRows = []) {
    const signals = [];
    const mergedRows = [
        ...(Array.isArray(historyRows) ? historyRows : []),
        ...(Array.isArray(messages) ? messages : []),
    ];

    for (const row of mergedRows) {
        const text = String(row.noteText || row.text || row.message_text || '').trim();
        const normalized = text.toLowerCase();
        if (!normalized) {
            continue;
        }

        if (normalized.includes('phỏng vấn') || normalized.includes('interview') || normalized.includes('lịch hẹn')) {
            signals.push(truncateText(text, 140));
        }

        if (normalized.includes('offer') || normalized.includes('đề nghị') || normalized.includes('nhận việc')) {
            signals.push(truncateText(text, 140));
        }

        if (normalized.includes('trúng tuyển') || normalized.includes('accepted') || normalized.includes('welcome aboard')) {
            signals.push(truncateText(text, 140));
        }

        if (normalized.includes('không phù hợp') || normalized.includes('từ chối') || normalized.includes('rejected')) {
            signals.push(truncateText(text, 140));
        }
    }

    return Array.from(new Set(signals)).slice(0, 8);
}

function formatInterviewScheduleLabel(schedule) {
    const dateValue = String(schedule?.scheduled_date || '').replace('T', ' ').trim();
    const timeValue = String(schedule?.scheduled_time || '').trim();
    return [dateValue, timeValue].filter((value) => value).join(' ') || 'Chưa đặt lịch';
}

function buildInterviewScheduleSignal(schedule) {
    if (!schedule || (!schedule.scheduled_date && !schedule.scheduled_time)) {
        return null;
    }

    return {
        status: String(schedule.status || 'scheduled'),
        scheduledDate: schedule.scheduled_date || '',
        scheduledTime: schedule.scheduled_time || '',
        location: schedule.location || '',
        meetingLink: schedule.meeting_link || '',
        notes: schedule.notes || '',
        label: formatInterviewScheduleLabel(schedule),
    };
}

function buildApplicationInsightPrompt(context) {
    const payload = {
        candidate: {
            name: context.application.candidateName,
            email: context.application.candidateEmail,
            bio: context.application.candidateBio,
            resumeUrl: context.application.candidateResumeUrl,
            profileSetupCompleted: context.application.profileSetupCompleted,
        },
        job: {
            title: context.application.title,
            company: context.application.company,
            location: context.application.location,
            salary: context.application.salary,
            category: context.application.category,
        },
        application: {
            currentStatus: context.application.status,
            appliedAt: context.application.appliedAt,
            updatedAt: context.application.updatedAt,
            coverLetter: context.application.coverLetter,
            cvUrl: context.application.cvUrl,
        },
        history: context.history.map((row) => ({
            oldStatus: row.oldStatus,
            newStatus: row.newStatus,
            noteText: row.noteText,
            changedAt: row.changedAt,
        })),
        recentMessages: context.messages.map((row) => ({
            senderType: row.senderType,
            text: row.text,
            sentAt: row.sentAt,
        })),
        interviewSignals: context.interviewSignals,
        interviewSchedule: context.interviewSchedule,
    };

    return [
        'Bạn là trợ lý tuyển dụng nội bộ.',
        'Hãy đọc hồ sơ ứng viên, nội dung chat, lịch sử trạng thái và dấu hiệu phỏng vấn để đề xuất trạng thái ứng tuyển tiếp theo.',
        'Chỉ được chọn một trong các trạng thái: pending, reviewing, interview, offered, accepted, rejected, withdrawn.',
        'Trả về JSON thuần với các trường: suggestedStatus, confidence, reasoning, signals.',
        'confidence là số từ 0 đến 1.',
        'reasoning viết ngắn gọn bằng tiếng Việt.',
        `Dữ liệu: ${JSON.stringify(payload)}`,
    ].join('\n');
}

function buildHeuristicApplicationInsight(context) {
    const currentStatus = normalizeInsightStatus(context.application.status);
    const messagesText = context.messages.map((row) => String(row.text || '').toLowerCase()).join(' \n ');
    const historyText = context.history.map((row) => String(row.noteText || '').toLowerCase()).join(' \n ');
    const signals = collectInterviewSignals(context.messages, context.history);
    const bioScore = String(context.application.candidateBio || '').trim().length > 80 ? 0.08 : 0;
    const resumeScore = String(context.application.candidateResumeUrl || '').trim() ? 0.04 : 0;

    if (context.interviewSchedule?.scheduledDate) {
        return {
            suggestedStatus: currentStatus === 'pending' || currentStatus === 'reviewing' ? 'interview' : currentStatus,
            confidence: 0.9,
            reasoning: `Đã có lịch phỏng vấn vào ${formatInterviewScheduleLabel({
                scheduled_date: context.interviewSchedule.scheduledDate,
                scheduled_time: context.interviewSchedule.scheduledTime,
            })}.`,
            signals: [
                ...signals,
                formatInterviewScheduleLabel({
                    scheduled_date: context.interviewSchedule.scheduledDate,
                    scheduled_time: context.interviewSchedule.scheduledTime,
                }),
            ].filter(Boolean),
            interviewSchedule: context.interviewSchedule,
            source: 'heuristic',
        };
    }

    if (messagesText.includes('từ chối') || historyText.includes('từ chối') || messagesText.includes('không phù hợp')) {
        return {
            suggestedStatus: 'rejected',
            confidence: 0.96,
            reasoning: 'Tin nhắn và lịch sử cho thấy ứng viên không còn phù hợp.',
            signals,
            source: 'heuristic',
        };
    }

    if (messagesText.includes('trúng tuyển') || messagesText.includes('welcome aboard') || historyText.includes('trúng tuyển')) {
        return {
            suggestedStatus: 'accepted',
            confidence: 0.98,
            reasoning: 'Có tín hiệu rõ ràng cho thấy ứng viên đã được nhận.',
            signals,
            source: 'heuristic',
        };
    }

    if (messagesText.includes('offer') || messagesText.includes('đề nghị') || historyText.includes('offer')) {
        return {
            suggestedStatus: 'offered',
            confidence: 0.9,
            reasoning: 'Nội dung chat cho thấy công ty đang đưa ra lời đề nghị làm việc.',
            signals,
            source: 'heuristic',
        };
    }

    if (messagesText.includes('phỏng vấn') || messagesText.includes('interview') || historyText.includes('phỏng vấn')) {
        return {
            suggestedStatus: 'interview',
            confidence: 0.86,
            reasoning: 'Chat hoặc lịch sử trạng thái có dấu hiệu mời phỏng vấn.',
            signals,
            source: 'heuristic',
        };
    }

    if (String(context.application.latestRecruiterMessage || '').trim()) {
        const recruiterMessage = String(context.application.latestRecruiterMessage).trim();
        return {
            suggestedStatus: currentStatus === 'pending' ? 'reviewing' : currentStatus,
            confidence: 0.7 + bioScore + resumeScore,
            reasoning: `Nhà tuyển dụng đã phản hồi: ${truncateText(recruiterMessage, 120)}`,
            signals,
            source: 'heuristic',
        };
    }

    if (currentStatus === 'pending') {
        return {
            suggestedStatus: 'reviewing',
            confidence: 0.58 + bioScore + resumeScore,
            reasoning: 'Đơn đã gửi được một thời gian và chưa có dấu hiệu từ chối.',
            signals,
            source: 'heuristic',
        };
    }

    return {
        suggestedStatus: currentStatus,
        confidence: 0.5,
        reasoning: 'Chưa đủ tín hiệu để thay đổi trạng thái.',
        signals,
        interviewSchedule: context.interviewSchedule,
        source: 'heuristic',
    };
}

async function loadApplicationInsightContext(connection, userId, jobId) {
    const companyColumn = jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company';
    const logoColumn = jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo';
    const salaryColumn = jobsSchemaMode === 'legacy'
        ? `
            CASE
                WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                    THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                WHEN j.salary_min IS NOT NULL
                    THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                ELSE 'Thỏa thuận'
            END
        `
        : 'j.salary';
    const categoryColumn = jobsSchemaMode === 'legacy' ? "COALESCE(j.level_name, j.employment_type, 'Khác')" : 'j.category';

    const [rows] = await connection.query(
        `
        SELECT
            a.id AS applicationId,
            a.job_id AS jobId,
            a.status,
            a.applied_at AS appliedAt,
            a.updated_at AS updatedAt,
            a.cover_letter AS coverLetter,
            a.cv_url AS cvUrl,
            ${logoColumn} AS companyLogo,
            j.title,
            ${companyColumn} AS company,
            j.location,
            ${salaryColumn} AS salary,
            ${categoryColumn} AS category,
            u.full_name AS candidateName,
            u.email AS candidateEmail,
            u.bio AS candidateBio,
            u.resume_url AS candidateResumeUrl,
            u.profile_setup_completed AS profileSetupCompleted,
            c.id AS conversationId,
            c.company_name AS conversationCompanyName,
            s.id AS interviewScheduleId,
            s.status AS interviewScheduleStatus,
            s.scheduled_date AS interviewScheduleDate,
            s.scheduled_time AS interviewScheduleTime,
            s.location AS interviewScheduleLocation,
            s.meeting_link AS interviewScheduleMeetingLink,
            s.notes AS interviewScheduleNotes,
            (
                SELECT m.message_text
                FROM messages m
                WHERE m.conversation_id = c.id
                  AND m.sender_type = 'recruiter'
                ORDER BY m.sent_at DESC, m.id DESC
                LIMIT 1
            ) AS latestRecruiterMessage,
            (
                SELECT m.sent_at
                FROM messages m
                WHERE m.conversation_id = c.id
                  AND m.sender_type = 'recruiter'
                ORDER BY m.sent_at DESC, m.id DESC
                LIMIT 1
            ) AS latestRecruiterMessageAt
        FROM applications a
        INNER JOIN jobs j ON j.id = a.job_id
        INNER JOIN users u ON u.id = a.user_id
        LEFT JOIN conversations c ON c.user_id = a.user_id AND c.job_id = a.job_id
        LEFT JOIN interview_schedules s ON s.application_id = a.id
        WHERE a.user_id = ? AND a.job_id = ?
        LIMIT 1
        `,
        [userId, jobId]
    );

    const application = rows[0];
    if (!application) {
        return null;
    }

    const [messageRows] = application.conversationId
        ? await connection.query(
            `
            SELECT
                m.sender_type AS senderType,
                m.message_text AS text,
                m.sent_at AS sentAt
            FROM messages m
            WHERE m.conversation_id = ?
            ORDER BY m.sent_at DESC, m.id DESC
            LIMIT 12
            `,
            [application.conversationId]
        )
        : [[]];

    const [historyRows] = await connection.query(
        `
        SELECT
            old_status AS oldStatus,
            new_status AS newStatus,
            note_text AS noteText,
            changed_at AS changedAt
        FROM application_status_history
        WHERE application_id = ?
        ORDER BY changed_at DESC, id DESC
        LIMIT 10
        `,
        [application.applicationId]
    );

    const messages = Array.isArray(messageRows) ? [...messageRows].reverse() : [];
    const history = Array.isArray(historyRows) ? [...historyRows].reverse() : [];
    const interviewSignals = collectInterviewSignals(messages, history);
    const interviewSchedule = buildInterviewScheduleSignal({
        status: application.interviewScheduleStatus,
        scheduled_date: application.interviewScheduleDate,
        scheduled_time: application.interviewScheduleTime,
        location: application.interviewScheduleLocation,
        meeting_link: application.interviewScheduleMeetingLink,
        notes: application.interviewScheduleNotes,
    });

    return {
        application,
        messages,
        history,
        interviewSignals,
        interviewSchedule,
    };
}

async function fetchOpenAiApplicationInsight(context) {
    if (!openAiApiKey) {
        return null;
    }

    const response = await fetch('https://api.openai.com/v1/chat/completions', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${openAiApiKey}`,
        },
        body: JSON.stringify({
            model: openAiModel,
            temperature: 0.2,
            response_format: { type: 'json_object' },
            messages: [
                {
                    role: 'system',
                    content: 'Bạn là trợ lý tuyển dụng. Chỉ trả về JSON hợp lệ.',
                },
                {
                    role: 'user',
                    content: buildApplicationInsightPrompt(context),
                },
            ],
        }),
    });

    if (!response.ok) {
        const errorText = await response.text();
        throw new Error(`OpenAI API error: ${response.status} ${errorText.slice(0, 200)}`);
    }

    const json = await response.json();
    const content = json?.choices?.[0]?.message?.content;
    const parsed = parseAssistantJson(content);
    if (!parsed) {
        return null;
    }

    const suggestedStatus = normalizeInsightStatus(parsed.suggestedStatus);
    const confidence = Number(parsed.confidence);

    return {
        suggestedStatus,
        confidence: Number.isFinite(confidence) ? Math.max(0, Math.min(confidence, 1)) : 0.7,
        reasoning: truncateText(parsed.reasoning || 'AI đã phân tích dữ liệu ứng tuyển.', 240),
        signals: Array.isArray(parsed.signals) ? parsed.signals.map((item) => truncateText(item, 140)).slice(0, 8) : [],
        source: 'openai',
        model: openAiModel,
    };
}

async function getApplicationInsight(connection, userId, jobId) {
    const context = await loadApplicationInsightContext(connection, userId, jobId);
    if (!context) {
        return null;
    }

    if (aiProvider === 'openai' && openAiApiKey) {
        try {
            const aiInsight = await fetchOpenAiApplicationInsight(context);
            if (aiInsight) {
                return {
                    context,
                    insight: aiInsight,
                };
            }
        } catch (err) {
            console.error('OpenAI insight error:', err.message);
        }
    }

    return {
        context,
        insight: buildHeuristicApplicationInsight(context),
    };
}

async function writeApplicationStatusChange(connection, application, newStatus, noteText, changedByUserId = null) {
    const normalizedNewStatus = normalizeApplicationStatus(newStatus);
    const normalizedOldStatus = normalizeApplicationStatus(application.status);

    if (normalizedNewStatus === normalizedOldStatus) {
        return false;
    }

    await connection.query(
        'UPDATE applications SET status = ?, updated_at = NOW() WHERE id = ?',
        [normalizedNewStatus, application.id]
    );

    await connection.query(
        `
        INSERT INTO application_status_history (
            application_id,
            old_status,
            new_status,
            note_text,
            changed_by_user_id
        )
        VALUES (?, ?, ?, ?, ?)
        `,
        [application.id, normalizedOldStatus, normalizedNewStatus, noteText, changedByUserId]
    );

    await connection.query(
        'UPDATE user_applied_jobs SET status = ? WHERE user_id = ? AND job_id = ?',
        [normalizedNewStatus, application.user_id, application.job_id]
    );

    return true;
}

async function runApplicationAutoStatusRules(connection, options = {}) {
    const conversationId = options.conversationId ? Number(options.conversationId) : null;
    const extraWhere = conversationId ? 'AND c.id = ?' : '';
    const params = conversationId ? [conversationId] : [];

    const [rows] = await connection.query(
        `
        SELECT
            a.id,
            a.user_id,
            a.job_id,
            a.status,
            a.applied_at,
            a.updated_at,
            c.id AS conversation_id,
            c.company_name,
            (
                SELECT m.message_text
                FROM messages m
                WHERE m.conversation_id = c.id
                  AND m.sender_type = 'recruiter'
                                ORDER BY m.sent_at DESC, m.id DESC
                LIMIT 1
            ) AS latest_recruiter_message,
            (
                                SELECT m.sent_at
                FROM messages m
                WHERE m.conversation_id = c.id
                  AND m.sender_type = 'recruiter'
                                ORDER BY m.sent_at DESC, m.id DESC
                LIMIT 1
            ) AS latest_recruiter_message_at
        FROM applications a
        LEFT JOIN conversations c
            ON c.user_id = a.user_id AND c.job_id = a.job_id
        WHERE a.status NOT IN ('accepted', 'rejected', 'withdrawn')
        ${extraWhere}
        `,
        params
    );

    const now = Date.now();
    let updatedCount = 0;

    for (const application of rows) {
        const currentStatus = normalizeApplicationStatus(application.status);
        const recruiterMessage = String(application.latest_recruiter_message || '').trim();
        const recruiterMessageStatus = extractAutoStatusFromMessage(recruiterMessage);
        const appliedAt = new Date(application.applied_at || application.updated_at || now);
        const appliedAgeHours = (now - appliedAt.getTime()) / (1000 * 60 * 60);

        let nextStatus = null;
        let noteText = '';

        if (aiAutoStatusEnabled) {
            try {
                const insightResult = await getApplicationInsight(connection, application.user_id, application.job_id);
                const aiInsight = insightResult?.insight;
                if (aiInsight) {
                    const suggestedStatus = normalizeInsightStatus(aiInsight.suggestedStatus);
                    const confidence = Number(aiInsight.confidence || 0);
                    if (
                        suggestedStatus &&
                        getApplicationStatusRank(suggestedStatus) > getApplicationStatusRank(currentStatus) &&
                        confidence >= 0.65
                    ) {
                        nextStatus = suggestedStatus;
                        noteText = buildAutoApplicationNote(nextStatus, `AI đề xuất: ${truncateText(aiInsight.reasoning, 180)}`);
                    }
                }
            } catch (err) {
                console.error('AI auto status error:', err.message);
            }
        }

        if (!nextStatus && recruiterMessageStatus && getApplicationStatusRank(recruiterMessageStatus) > getApplicationStatusRank(currentStatus)) {
            nextStatus = recruiterMessageStatus;
            noteText = buildAutoApplicationNote(nextStatus, `Dựa trên tin nhắn gần nhất: ${recruiterMessage}`);
        } else if (!nextStatus && currentStatus === 'pending' && recruiterMessage) {
            nextStatus = 'reviewing';
            noteText = buildAutoApplicationNote(nextStatus, `Nhà tuyển dụng đã phản hồi: ${recruiterMessage}`);
        } else if (!nextStatus && currentStatus === 'pending' && appliedAgeHours >= 48) {
            nextStatus = 'reviewing';
            noteText = buildAutoApplicationNote(nextStatus, 'Đơn đã chờ hơn 48 giờ');
        } else if (!nextStatus && currentStatus === 'reviewing' && appliedAgeHours >= 72 && !recruiterMessage) {
            nextStatus = 'interview';
            noteText = buildAutoApplicationNote(nextStatus, 'Đơn đã ở trạng thái xem xét hơn 72 giờ');
        }

        if (nextStatus) {
            const changed = await writeApplicationStatusChange(connection, application, nextStatus, noteText);
            if (changed) {
                updatedCount += 1;
            }
        }
    }

    return updatedCount;
}

async function requireAuth(req, res, next) {
    const userId = parseUserIdFromAuthorization(req.headers.authorization);
    if (!userId) {
        return res.status(401).json({
            success: false,
            message: 'PhiÃªn Ä‘Äƒng nháº­p khÃ´ng há»£p lá»‡. Vui lÃ²ng Ä‘Äƒng nháº­p láº¡i.',
        });
    }

    const [rows] = await pool.execute(
        'SELECT id, full_name, email, phone, address, bio, resume_url, profile_setup_completed FROM users WHERE id = ? LIMIT 1',
        [userId]
    );

    const user = rows[0];
    if (!user) {
        return res.status(401).json({
            success: false,
            message: 'NgÆ°á»i dÃ¹ng khÃ´ng tá»“n táº¡i.',
        });
    }

    req.authUser = user;
    return next();
}

async function ensureOptionalUserColumns(connection) {
    const statements = [
        'ALTER TABLE users ADD COLUMN phone VARCHAR(20) NULL',
        'ALTER TABLE users ADD COLUMN address VARCHAR(255) NULL',
        'ALTER TABLE users ADD COLUMN bio TEXT NULL',
        'ALTER TABLE users ADD COLUMN resume_url VARCHAR(255) NULL',
        'ALTER TABLE users ADD COLUMN profile_setup_completed TINYINT(1) NOT NULL DEFAULT 0',
    ];

    for (const statement of statements) {
        try {
            await connection.query(statement);
        } catch (err) {
            if (err.code !== 'ER_DUP_FIELDNAME') {
                throw err;
            }
        }
    }
}

async function ensureOptionalConversationColumns(connection) {
    const statements = [
        'ALTER TABLE conversations ADD COLUMN is_muted TINYINT(1) NOT NULL DEFAULT 0',
        'ALTER TABLE conversations ADD COLUMN is_archived TINYINT(1) NOT NULL DEFAULT 0',
    ];

    for (const statement of statements) {
        try {
            await connection.query(statement);
        } catch (err) {
            if (err.code !== 'ER_DUP_FIELDNAME') {
                throw err;
            }
        }
    }
}

async function ensureOptionalCompanyColumns(connection) {
    const statements = [
        'ALTER TABLE companies ADD COLUMN contact_email VARCHAR(255) NULL',
    ];

    for (const statement of statements) {
        try {
            await connection.query(statement);
        } catch (err) {
            if (err.code !== 'ER_DUP_FIELDNAME') {
                throw err;
            }
        }
    }
}

async function syncCompaniesFromJobs(connection) {
    const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';
    const logoColumn = jobsSchemaMode === 'legacy' ? "'🏢'" : 'company_logo';
    const activeWhere = jobsSchemaMode === 'legacy' ? 'WHERE is_active = 1' : '';

    const [rows] = await connection.query(
        `
        SELECT
            ${companyColumn} AS company_name,
            ${logoColumn} AS company_logo,
            MIN(location) AS company_location
        FROM jobs
        ${activeWhere}
        GROUP BY ${companyColumn}, ${logoColumn}
        `
    );

    for (const row of rows) {
        const name = String(row.company_name || '').trim();
        if (!name) {
            continue;
        }

        const logo = String(row.company_logo || '🏢').trim() || '🏢';
        const location = String(row.company_location || '').trim() || null;
        const emailDomain = name
            .toLowerCase()
            .replace(/[^a-z0-9]+/g, '')
            .replace(/^\d+/, '') || 'company';
        const fallbackEmail = `hr@${emailDomain}.vn`;

        await connection.query(
            `
            INSERT INTO companies (
                name,
                logo,
                location,
                website,
                contact_email,
                description,
                company_size,
                industry
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                logo = COALESCE(NULLIF(companies.logo, ''), VALUES(logo)),
                location = COALESCE(NULLIF(companies.location, ''), VALUES(location)),
                website = COALESCE(NULLIF(companies.website, ''), VALUES(website)),
                contact_email = COALESCE(NULLIF(companies.contact_email, ''), VALUES(contact_email)),
                description = COALESCE(NULLIF(companies.description, ''), VALUES(description)),
                company_size = COALESCE(NULLIF(companies.company_size, ''), VALUES(company_size)),
                industry = COALESCE(NULLIF(companies.industry, ''), VALUES(industry))
            `,
            [
                name,
                logo,
                location,
                `https://www.${emailDomain}.vn`,
                fallbackEmail,
                `Hồ sơ công ty ${name} được đồng bộ tự động từ dữ liệu tin tuyển dụng.`,
                '200-500',
                'Công nghệ',
            ]
        );
    }
}

async function backfillApplicationsFromAppliedJobs(connection) {
    const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';

    const [rows] = await connection.query(
        `
        SELECT
            uaj.user_id,
            uaj.job_id,
            uaj.status AS applied_status,
            uaj.applied_at,
            j.${companyColumn} AS company_name
        FROM user_applied_jobs uaj
        INNER JOIN jobs j ON j.id = uaj.job_id
        LEFT JOIN applications a
            ON a.user_id = uaj.user_id AND a.job_id = uaj.job_id
        WHERE a.id IS NULL
        `
    );

    for (const row of rows) {
        const userId = Number(row.user_id || 0);
        const jobId = Number(row.job_id || 0);
        const status = normalizeApplicationStatus(row.applied_status);

        if (!userId || !jobId) {
            continue;
        }

        const [insertResult] = await connection.query(
            'INSERT INTO applications (user_id, job_id, status, applied_at, updated_at) VALUES (?, ?, ?, ?, ?)',
            [userId, jobId, status, row.applied_at || new Date(), row.applied_at || new Date()]
        );

        const applicationId = Number(insertResult.insertId || 0);
        if (!applicationId) {
            continue;
        }

        await connection.query(
            `
            INSERT INTO application_status_history (
                application_id,
                old_status,
                new_status,
                note_text,
                changed_by_user_id,
                changed_at
            )
            VALUES (?, NULL, ?, ?, ?, ?)
            `,
            [
                applicationId,
                status,
                'Đơn ứng tuyển đã được đồng bộ từ dữ liệu ứng tuyển cũ',
                userId,
                row.applied_at || new Date(),
            ]
        );
    }
}

async function seedJobs(connection) {
    const [rows] = await connection.query('SELECT COUNT(*) AS total FROM jobs');
    const total = Number(rows[0]?.total || 0);
    if (total > 0) {
        return;
    }

    const insertQuery = `
        INSERT INTO jobs (company_logo, title, company, location, salary, category)
        VALUES
            ('ðŸ¢', 'Senior UI/UX Designer', 'Flutter Studio', 'Há»“ ChÃ­ Minh, Viá»‡t Nam', '20 - 30 triá»‡u', 'Design'),
            ('ðŸš€', 'Product Designer', 'Creative Lab', 'HÃ  Ná»™i, Viá»‡t Nam', '15 - 25 triá»‡u', 'Design'),
            ('ðŸ’¼', 'Mobile Developer', 'Tech Vision', 'ÄÃ  Náºµng, Viá»‡t Nam', '18 - 28 triá»‡u', 'Engineering'),
            ('ðŸ“ˆ', 'Digital Marketing Specialist', 'Growth House', 'Há»“ ChÃ­ Minh, Viá»‡t Nam', '14 - 22 triá»‡u', 'Marketing'),
            ('ðŸ¤', 'Sales Executive', 'Viet Commerce', 'HÃ  Ná»™i, Viá»‡t Nam', '12 - 20 triá»‡u', 'Sales'),
            ('âš™ï¸', 'QA Engineer', 'App Labs', 'ÄÃ  Náºµng, Viá»‡t Nam', '16 - 24 triá»‡u', 'Engineering')
    `;

    await connection.query(insertQuery);
}

async function seedAdditionalJobs(connection) {
    const jobs = [
        { logo: '🏢', title: 'Flutter Developer', company: 'Sapo', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 22000000, salaryMax: 35000000, categoryId: 2, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🚀', title: 'Senior Flutter Engineer', company: 'MoMo', location: 'Hà Nội, Việt Nam', salaryMin: 30000000, salaryMax: 45000000, categoryId: 2, level: 'Senior', employmentType: 'full_time' },
        { logo: '💼', title: 'Mobile App Developer', company: 'Zalo', location: 'Đà Nẵng, Việt Nam', salaryMin: 24000000, salaryMax: 38000000, categoryId: 2, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '📱', title: 'iOS Developer', company: 'Tiki', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 28000000, salaryMax: 40000000, categoryId: 2, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🤖', title: 'AI Engineer', company: 'VinAI', location: 'Hà Nội, Việt Nam', salaryMin: 35000000, salaryMax: 55000000, categoryId: 2, level: 'Senior', employmentType: 'full_time' },
        { logo: '☁️', title: 'DevOps Engineer', company: 'VNG', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 26000000, salaryMax: 42000000, categoryId: 2, level: 'Senior', employmentType: 'full_time' },
        { logo: '🧪', title: 'QA Engineer', company: 'App Labs', location: 'Đà Nẵng, Việt Nam', salaryMin: 16000000, salaryMax: 24000000, categoryId: 2, level: 'Junior', employmentType: 'full_time' },
        { logo: '🎨', title: 'UI/UX Designer', company: 'Sapo', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 18000000, salaryMax: 28000000, categoryId: 1, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🧩', title: 'Product Designer', company: 'Creative Lab', location: 'Hà Nội, Việt Nam', salaryMin: 20000000, salaryMax: 30000000, categoryId: 1, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '📊', title: 'Data Analyst', company: 'Shopee', location: 'Hà Nội, Việt Nam', salaryMin: 18000000, salaryMax: 32000000, categoryId: 3, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '📈', title: 'Data Scientist', company: 'Grab', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 30000000, salaryMax: 50000000, categoryId: 3, level: 'Senior', employmentType: 'full_time' },
        { logo: '🧠', title: 'Machine Learning Engineer', company: 'VinAI', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 35000000, salaryMax: 60000000, categoryId: 3, level: 'Senior', employmentType: 'full_time' },
        { logo: '📣', title: 'Digital Marketing Specialist', company: 'Growth House', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 14000000, salaryMax: 22000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🔎', title: 'SEO Specialist', company: 'Local Brand', location: 'Hà Nội, Việt Nam', salaryMin: 12000000, salaryMax: 20000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '💬', title: 'Content Creator', company: 'Social House', location: 'Đà Nẵng, Việt Nam', salaryMin: 10000000, salaryMax: 18000000, categoryId: 4, level: 'Junior', employmentType: 'part_time' },
        { logo: '🤝', title: 'Sales Executive', company: 'Viet Commerce', location: 'Hà Nội, Việt Nam', salaryMin: 12000000, salaryMax: 20000000, categoryId: 4, level: 'Junior', employmentType: 'full_time' },
        { logo: '🏪', title: 'Account Executive', company: 'Brand One', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 15000000, salaryMax: 26000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🎯', title: 'Business Development', company: 'FastGrow', location: 'Hà Nội, Việt Nam', salaryMin: 20000000, salaryMax: 34000000, categoryId: 4, level: 'Senior', employmentType: 'full_time' },
        { logo: '🛒', title: 'E-commerce Specialist', company: 'Tiki', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 18000000, salaryMax: 30000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🗂️', title: 'Product Manager', company: 'Tech Vision', location: 'Hà Nội, Việt Nam', salaryMin: 32000000, salaryMax: 48000000, categoryId: 3, level: 'Senior', employmentType: 'full_time' },
        { logo: '🧭', title: 'Project Coordinator', company: 'Flutter Studio', location: 'Đà Nẵng, Việt Nam', salaryMin: 14000000, salaryMax: 24000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🧰', title: 'Technical Writer', company: 'Docs Lab', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 16000000, salaryMax: 24000000, categoryId: 4, level: 'Mid Level', employmentType: 'part_time' },
        { logo: '🎓', title: 'HR Specialist', company: 'People First', location: 'Hà Nội, Việt Nam', salaryMin: 13000000, salaryMax: 22000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🏛️', title: 'Finance Analyst', company: 'FinCorp', location: 'Hồ Chí Minh, Việt Nam', salaryMin: 22000000, salaryMax: 34000000, categoryId: 4, level: 'Mid Level', employmentType: 'full_time' },
        { logo: '🔐', title: 'Security Engineer', company: 'SecureNet', location: 'Đà Nẵng, Việt Nam', salaryMin: 28000000, salaryMax: 46000000, categoryId: 2, level: 'Senior', employmentType: 'full_time' },
    ];

    for (const job of jobs) {
        if (jobsSchemaMode === 'legacy') {
            await connection.query(
                `
                INSERT INTO jobs (
                    category_id,
                    company_name,
                    title,
                    description,
                    location,
                    salary_min,
                    salary_max,
                    level_name,
                    employment_type,
                    is_active,
                    published_at
                )
                SELECT ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, NOW()
                FROM DUAL
                WHERE NOT EXISTS (
                    SELECT 1 FROM jobs WHERE title = ? AND company_name = ? LIMIT 1
                )
                `,
                [job.categoryId, job.company, job.title, '', job.location, job.salaryMin, job.salaryMax, job.level, job.employmentType, job.title, job.company]
            );
        } else {
            await connection.query(
                `
                INSERT INTO jobs (company_logo, title, company, location, salary, category)
                SELECT ?, ?, ?, ?, ?, ?
                FROM DUAL
                WHERE NOT EXISTS (
                    SELECT 1 FROM jobs WHERE title = ? AND company = ? LIMIT 1
                )
                `,
                [job.logo, job.title, job.company, job.location, `${job.salaryMin / 1000000} - ${job.salaryMax / 1000000} triệu`, job.category, job.title, job.company]
            );
        }
    }
}

async function detectJobsSchemaMode(connection) {
    const [columns] = await connection.query('SHOW COLUMNS FROM jobs');
    const columnNames = new Set(columns.map((col) => col.Field));

    if (columnNames.has('company_logo')) {
        return 'simple';
    }
    return 'legacy';
}

async function seedConversations(connection) {
    const [rows] = await connection.query('SELECT COUNT(*) AS total FROM conversations');
    const total = Number(rows[0]?.total || 0);
    if (total > 0) {
        return;
    }

    try {
        const [users] = await connection.query('SELECT id FROM users ORDER BY id ASC LIMIT 1');
        const firstUserId = Number(users[0]?.id || 0);
        if (!firstUserId) {
            return;
        }

        const [jobs] = await connection.query('SELECT id FROM jobs ORDER BY id ASC LIMIT 3');
        const jobIds = jobs.map((row) => Number(row.id));

        await connection.query(
            `
            INSERT INTO conversations (user_id, company_name, job_id, last_message_at)
            VALUES (?, 'Flutter Studio', ?, NOW()), (?, 'Creative Lab', ?, NOW()), (?, 'Tech Vision', ?, NOW())
        `,
            [
                firstUserId,
                jobIds[0] || null,
                firstUserId,
                jobIds[1] || null,
                firstUserId,
                jobIds[2] || null,
            ]
        );

        const [conversations] = await connection.query(
            'SELECT id, company_name FROM conversations WHERE user_id = ? ORDER BY id ASC LIMIT 3',
            [firstUserId]
        );

        for (const conversation of conversations) {
            await connection.query(
                `
                INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read)
                VALUES (?, 'recruiter', NULL, ?, 0), (?, 'candidate', ?, ?, 1)
            `,
                [
                    conversation.id,
                    `Chúng tôi đã nhận được hồ sơ của bạn tại ${conversation.company_name}.`,
                    conversation.id,
                    firstUserId,
                    'Cảm ơn anh/chị, tôi mong sớm nhận phản hồi.',
                ]
            );
        }
    } catch (err) {
        // Silently fail on seed errors
    }
}

async function ensureAppliedJobConversations(connection) {
    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';
        const [rows] = await connection.query(
            `
            SELECT
                uaj.user_id,
                j.id AS job_id,
                j.${companyColumn} AS company_name
            FROM user_applied_jobs uaj
            INNER JOIN jobs j ON j.id = uaj.job_id
        `
        );

        for (const row of rows) {
            const userId = Number(row.user_id || 0);
            const jobId = Number(row.job_id || 0);
            const companyName = String(row.company_name || '').trim();

            if (!userId || !jobId || !companyName) {
                continue;
            }

            const [existingConversations] = await connection.query(
                'SELECT id FROM conversations WHERE user_id = ? AND company_name = ? LIMIT 1',
                [userId, companyName]
            );

            if (existingConversations[0]) {
                continue;
            }

            await connection.query(
                `
                INSERT INTO conversations (user_id, company_name, job_id, last_message_at)
                VALUES (?, ?, ?, NOW())
            `,
                [userId, companyName, jobId]
            );

            const [conversationRows] = await connection.query(
                'SELECT id FROM conversations WHERE user_id = ? AND company_name = ? ORDER BY id DESC LIMIT 1',
                [userId, companyName]
            );

            const conversationId = Number(conversationRows[0]?.id || 0);
            if (!conversationId) {
                continue;
            }

            await connection.query(
                `
                INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read)
                VALUES (?, 'recruiter', NULL, ?, 0)
            `,
                [
                    conversationId,
                    `Chào bạn, ${companyName} đã nhận hồ sơ. Bạn có thể giới thiệu ngắn về kinh nghiệm gần đây không?`,
                ]
            );
        }
    } catch (err) {
        // Silently fail on backfill errors
    }
}

async function initDB() {
    try {
        const connection = await mysql.createConnection(dbConfig);
        await connection.query(`CREATE DATABASE IF NOT EXISTS \`${dbName}\``);
        await connection.query(`USE \`${dbName}\``);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS users (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                full_name VARCHAR(120) NOT NULL,
                email VARCHAR(191) NOT NULL,
                password VARCHAR(255) NOT NULL,
                phone VARCHAR(20) NULL,
                address VARCHAR(255) NULL,
                bio TEXT NULL,
                resume_url VARCHAR(255) NULL,
                PRIMARY KEY (id),
                UNIQUE KEY uq_users_email (email)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await ensureOptionalUserColumns(connection);
        await connection.query('UPDATE users SET profile_setup_completed = 1 WHERE profile_setup_completed = 0');

        await connection.query(`
            CREATE TABLE IF NOT EXISTS jobs (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                company_logo VARCHAR(20) NOT NULL,
                title VARCHAR(150) NOT NULL,
                company VARCHAR(150) NOT NULL,
                location VARCHAR(150) NOT NULL,
                salary VARCHAR(80) NOT NULL,
                category VARCHAR(60) NOT NULL,
                PRIMARY KEY (id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        jobsSchemaMode = await detectJobsSchemaMode(connection);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_saved_jobs (
                user_id INT UNSIGNED NOT NULL,
                job_id INT UNSIGNED NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (user_id, job_id),
                CONSTRAINT fk_saved_jobs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                CONSTRAINT fk_saved_jobs_job FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_applied_jobs (
                user_id INT UNSIGNED NOT NULL,
                job_id INT UNSIGNED NOT NULL,
                status VARCHAR(30) NOT NULL DEFAULT 'submitted',
                applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (user_id, job_id),
                CONSTRAINT fk_applied_jobs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                CONSTRAINT fk_applied_jobs_job FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS applications (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                job_id INT UNSIGNED NOT NULL,
                status ENUM('pending', 'reviewing', 'interview', 'offered', 'accepted', 'rejected', 'withdrawn') NOT NULL DEFAULT 'pending',
                cover_letter TEXT NULL,
                cv_url VARCHAR(500) NULL,
                applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                UNIQUE KEY uq_applications_user_job (user_id, job_id),
                KEY idx_applications_status (status),
                KEY idx_applications_job (job_id),
                CONSTRAINT fk_applications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                CONSTRAINT fk_applications_job FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS application_status_history (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                application_id INT UNSIGNED NOT NULL,
                old_status ENUM('pending', 'reviewing', 'interview', 'offered', 'accepted', 'rejected', 'withdrawn') NULL,
                new_status ENUM('pending', 'reviewing', 'interview', 'offered', 'accepted', 'rejected', 'withdrawn') NOT NULL,
                note_text VARCHAR(500) NULL,
                changed_by_user_id INT UNSIGNED NULL,
                changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_app_status_history_app (application_id),
                KEY idx_app_status_history_changed_by (changed_by_user_id),
                CONSTRAINT fk_app_status_history_app FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE,
                CONSTRAINT fk_app_status_history_user FOREIGN KEY (changed_by_user_id) REFERENCES users(id) ON DELETE SET NULL
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS interview_schedules (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                application_id INT UNSIGNED NOT NULL,
                user_id INT UNSIGNED NOT NULL,
                job_id INT UNSIGNED NOT NULL,
                scheduled_date DATE NOT NULL,
                scheduled_time TIME NOT NULL,
                timezone VARCHAR(64) NULL,
                location VARCHAR(255) NULL,
                meeting_link VARCHAR(500) NULL,
                notes TEXT NULL,
                status ENUM('scheduled', 'rescheduled', 'completed', 'cancelled') NOT NULL DEFAULT 'scheduled',
                created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                UNIQUE KEY uq_interview_schedule_app (application_id),
                KEY idx_interview_schedule_user (user_id),
                KEY idx_interview_schedule_job (job_id),
                KEY idx_interview_schedule_date (scheduled_date, scheduled_time),
                CONSTRAINT fk_interview_schedule_app FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE,
                CONSTRAINT fk_interview_schedule_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                CONSTRAINT fk_interview_schedule_job FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await backfillApplicationsFromAppliedJobs(connection);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS conversations (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                company_id INT UNSIGNED NOT NULL,
                company_name VARCHAR(150) NOT NULL,
                company_avatar VARCHAR(20) NOT NULL,
                is_online BOOLEAN DEFAULT TRUE,
                last_message VARCHAR(500),
                last_message_at TIMESTAMP NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                UNIQUE KEY uq_conv (user_id, company_id),
                CONSTRAINT fk_conv_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await ensureOptionalConversationColumns(connection);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS messages (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                conversation_id INT UNSIGNED NOT NULL,
                sender_id INT UNSIGNED NOT NULL,
                sender_name VARCHAR(150) NOT NULL,
                text TEXT NOT NULL,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                CONSTRAINT fk_msg_conv FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
                CONSTRAINT fk_msg_sender FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS companies (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                name VARCHAR(150) NOT NULL,
                logo VARCHAR(20) NOT NULL DEFAULT '🏢',
                industry VARCHAR(120) NULL,
                company_size VARCHAR(60) NULL,
                location VARCHAR(150) NULL,
                website VARCHAR(255) NULL,
                description TEXT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                UNIQUE KEY uq_companies_name (name)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await ensureOptionalCompanyColumns(connection);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS company_reviews (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                company_id INT UNSIGNED NOT NULL,
                user_id INT UNSIGNED NOT NULL,
                rating TINYINT UNSIGNED NOT NULL,
                title VARCHAR(150) NULL,
                content TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_company_reviews_company (company_id),
                KEY idx_company_reviews_user (user_id),
                CONSTRAINT fk_company_reviews_company FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE,
                CONSTRAINT fk_company_reviews_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS company_followers (
                company_id INT UNSIGNED NOT NULL,
                user_id INT UNSIGNED NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (company_id, user_id),
                KEY idx_company_followers_user (user_id),
                CONSTRAINT fk_company_followers_company FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE,
                CONSTRAINT fk_company_followers_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS saved_searches (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                name VARCHAR(150) NOT NULL,
                keyword VARCHAR(150) NULL,
                location VARCHAR(150) NULL,
                category VARCHAR(80) NULL,
                salary_range VARCHAR(80) NULL,
                notify_on_new_job TINYINT(1) NOT NULL DEFAULT 1,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_saved_searches_user (user_id),
                CONSTRAINT fk_saved_searches_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS app_notifications (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                type VARCHAR(60) NOT NULL,
                title VARCHAR(200) NOT NULL,
                message TEXT NOT NULL,
                action_route VARCHAR(120) NULL,
                is_read TINYINT(1) NOT NULL DEFAULT 0,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_notifications_user (user_id),
                KEY idx_notifications_read (user_id, is_read),
                CONSTRAINT fk_app_notifications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS notification_settings (
                user_id INT UNSIGNED NOT NULL,
                job_alerts TINYINT(1) NOT NULL DEFAULT 1,
                messages_alerts TINYINT(1) NOT NULL DEFAULT 1,
                application_alerts TINYINT(1) NOT NULL DEFAULT 1,
                marketing_alerts TINYINT(1) NOT NULL DEFAULT 0,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (user_id),
                CONSTRAINT fk_notification_settings_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS feedback_entries (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NULL,
                rating TINYINT UNSIGNED NOT NULL,
                subject VARCHAR(150) NOT NULL,
                message TEXT NOT NULL,
                status VARCHAR(30) NOT NULL DEFAULT 'new',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_feedback_user (user_id),
                CONSTRAINT fk_feedback_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS support_tickets (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                category VARCHAR(80) NOT NULL,
                subject VARCHAR(150) NOT NULL,
                message TEXT NOT NULL,
                status VARCHAR(30) NOT NULL DEFAULT 'open',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_support_tickets_user (user_id),
                CONSTRAINT fk_support_tickets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS premium_subscriptions (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                plan_name VARCHAR(80) NOT NULL,
                status VARCHAR(30) NOT NULL DEFAULT 'active',
                starts_at DATETIME NOT NULL,
                ends_at DATETIME NOT NULL,
                auto_renew TINYINT(1) NOT NULL DEFAULT 0,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_premium_user (user_id),
                CONSTRAINT fk_premium_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS two_factor_settings (
                user_id INT UNSIGNED NOT NULL,
                enabled TINYINT(1) NOT NULL DEFAULT 0,
                method VARCHAR(30) NOT NULL DEFAULT 'sms',
                phone VARCHAR(20) NULL,
                secret_reference VARCHAR(255) NULL,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (user_id),
                CONSTRAINT fk_two_factor_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_skills (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                skill_name VARCHAR(120) NOT NULL,
                proficiency_level VARCHAR(40) NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_user_skills_user (user_id),
                CONSTRAINT fk_user_skills_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_educations (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                school_name VARCHAR(150) NOT NULL,
                degree VARCHAR(120) NULL,
                field_of_study VARCHAR(120) NULL,
                start_year SMALLINT UNSIGNED NULL,
                end_year SMALLINT UNSIGNED NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_user_educations_user (user_id),
                CONSTRAINT fk_user_educations_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_certifications (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                certification_name VARCHAR(150) NOT NULL,
                issuer VARCHAR(150) NULL,
                issued_at DATE NULL,
                expires_at DATE NULL,
                certificate_url VARCHAR(255) NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_user_certifications_user (user_id),
                CONSTRAINT fk_user_certifications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_languages (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                language_name VARCHAR(120) NOT NULL,
                proficiency_level VARCHAR(40) NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_user_languages_user (user_id),
                CONSTRAINT fk_user_languages_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS user_job_preferences (
                user_id INT UNSIGNED NOT NULL,
                preferred_location VARCHAR(150) NULL,
                minimum_salary VARCHAR(80) NULL,
                job_types JSON NULL,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (user_id),
                CONSTRAINT fk_user_job_preferences_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await connection.query(`
            CREATE TABLE IF NOT EXISTS portfolio_items (
                id INT UNSIGNED NOT NULL AUTO_INCREMENT,
                user_id INT UNSIGNED NOT NULL,
                title VARCHAR(150) NOT NULL,
                description TEXT NULL,
                item_type VARCHAR(50) NOT NULL DEFAULT 'file',
                file_url VARCHAR(255) NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id),
                KEY idx_portfolio_items_user (user_id),
                CONSTRAINT fk_portfolio_items_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        await seedConversations(connection);
        await ensureAppliedJobConversations(connection);
        await seedAdditionalJobs(connection);
        await syncCompaniesFromJobs(connection);
        await runApplicationAutoStatusRules(connection);
        await connection.end();

        pool = mysql.createPool({
            ...dbConfig,
            database: dbName,
            waitForConnections: true,
            connectionLimit: 10,
            queueLimit: 0,
        });

        console.log(`Database users/jobs/dashboard ready (schema: ${jobsSchemaMode})`);
    } catch (err) {
        console.error('âŒ Lá»—i khá»Ÿi táº¡o Database:', err.message);
        process.exit(1);
    }
}

app.post('/register', async (req, res) => {
    const { full_name, email, password } = req.body;

    try {
        if (!full_name || !email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Vui lÃ²ng nháº­p Ä‘áº§y Ä‘á»§ thÃ´ng tin',
            });
        }

        const [result] = await pool.execute(
            'INSERT INTO users (full_name, email, password) VALUES (?, ?, ?)',
            [full_name, email, password]
        );

        const [rows] = await pool.execute(
            'SELECT id, full_name, email, profile_setup_completed FROM users WHERE id = ? LIMIT 1',
            [result.insertId]
        );

        const inserted = rows[0];
        const token = `token_${inserted.id}_${Date.now()}`;

        return res.status(200).json({
            success: true,
            message: 'ÄÄƒng kÃ½ thÃ nh cÃ´ng',
            data: {
                id: inserted.id,
                name: inserted.full_name,
                email: inserted.email,
                token,
                profileSetupCompleted: false,
            },
        });
    } catch (err) {
        if (err && err.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({
                success: false,
                message: 'Email Ä‘Ã£ tá»“n táº¡i',
            });
        }

        return res.status(500).json({
            success: false,
            message: 'Lá»—i server khi Ä‘Äƒng kÃ½',
        });
    }
});

app.post('/login', async (req, res) => {
    const { email, password } = req.body;

    try {
        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: 'email vÃ  password lÃ  báº¯t buá»™c',
            });
        }

        const [rows] = await pool.execute(
            'SELECT id, full_name, email, profile_setup_completed FROM users WHERE email = ? AND password = ? LIMIT 1',
            [email, password]
        );

        const user = rows[0];
        if (!user) {
            return res.status(401).json({
                success: false,
                message: 'Email hoáº·c máº­t kháº©u khÃ´ng Ä‘Ãºng',
            });
        }

        const token = `token_${user.id}_${Date.now()}`;
        return res.status(200).json({
            success: true,
            message: 'ÄÄƒng nháº­p thÃ nh cÃ´ng',
            data: {
                id: user.id,
                name: user.full_name,
                email: user.email,
                token,
                profileSetupCompleted: Boolean(user.profile_setup_completed),
            },
        });
    } catch (err) {
        return res.status(500).json({
            success: false,
            message: 'Lá»—i server',
        });
    }
});

app.post('/user/profile/setup-complete', requireAuth, async (req, res) => {
    try {
        await pool.execute(
            'UPDATE users SET profile_setup_completed = 1 WHERE id = ?',
            [req.authUser.id]
        );

        return res.status(200).json({
            success: true,
            message: 'Đã hoàn tất thiết lập hồ sơ',
        });
    } catch (err) {
        console.error('POST /user/profile/setup-complete error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể cập nhật trạng thái hồ sơ',
        });
    }
});

app.get('/user/profile', requireAuth, async (req, res) => {
    const user = req.authUser;

    return res.status(200).json({
        success: true,
        data: {
            id: user.id,
            name: user.full_name,
            email: user.email,
            phone: user.phone || '',
            address: user.address || '',
            bio: user.bio || '',
            resumeUrl: user.resume_url || '',
            profileSetupCompleted: Boolean(user.profile_setup_completed),
        },
    });
});

app.put('/user/profile', requireAuth, async (req, res) => {
    const userId = req.authUser.id;
    const currentUser = req.authUser;

    const name = req.body?.name ?? currentUser.full_name;
    const email = req.body?.email ?? currentUser.email;
    const phone = req.body?.phone ?? currentUser.phone ?? '';
    const address = req.body?.address ?? currentUser.address ?? '';
    const bio = req.body?.bio ?? currentUser.bio ?? '';
    const resumeUrl = req.body?.resumeUrl ?? currentUser.resume_url ?? '';

    if (!name || !email) {
        return res.status(400).json({
            success: false,
            message: 'name va email la bat buoc',
        });
    }

    try {
        await pool.execute(
            `
            UPDATE users
            SET full_name = ?, email = ?, phone = ?, address = ?, bio = ?, resume_url = ?
            WHERE id = ?
            `,
            [name, email, phone, address, bio, resumeUrl, userId]
        );

        const [rows] = await pool.execute(
            'SELECT id, full_name, email, phone, address, bio, resume_url, profile_setup_completed FROM users WHERE id = ? LIMIT 1',
            [userId]
        );

        const user = rows[0];
        return res.status(200).json({
            success: true,
            message: 'Cap nhat profile thanh cong',
            data: {
                id: user.id,
                name: user.full_name,
                email: user.email,
                phone: user.phone || '',
                address: user.address || '',
                bio: user.bio || '',
                resumeUrl: user.resume_url || '',
                profileSetupCompleted: Boolean(user.profile_setup_completed),
            },
        });
    } catch (err) {
        if (err && err.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({
                success: false,
                message: 'Email da ton tai',
            });
        }

        console.error('PUT /user/profile error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Khong the cap nhat profile',
        });
    }
});

app.get('/jobs', requireAuth, async (req, res) => {
    try {
        const userId = req.authUser.id;

        const sql = jobsSchemaMode === 'legacy'
            ? `
            SELECT
                j.id,
                COALESCE(c.id, 0) AS companyId,
                '💼' AS companyLogo,
                j.title,
                j.company_name AS company,
                COALESCE(j.location, 'Không rõ') AS location,
                CASE
                    WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                    WHEN j.salary_min IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                    ELSE 'Thỏa thuận'
                END AS salary,
                COALESCE(j.level_name, j.employment_type, 'Khác') AS category,
                CASE WHEN usj.user_id IS NULL THEN 0 ELSE 1 END AS isSaved,
                CASE WHEN uaj.user_id IS NULL THEN 0 ELSE 1 END AS isApplied
            FROM jobs j
            LEFT JOIN user_saved_jobs usj
                ON usj.job_id = j.id AND usj.user_id = ?
            LEFT JOIN user_applied_jobs uaj
                ON uaj.job_id = j.id AND uaj.user_id = ?
            LEFT JOIN companies c
                ON LOWER(c.name) = LOWER(j.company_name)
            WHERE j.is_active = 1
            ORDER BY j.published_at DESC, j.id DESC
            `
            : `
            SELECT
                j.id,
                COALESCE(c.id, 0) AS companyId,
                j.company_logo AS companyLogo,
                j.title,
                j.company,
                j.location,
                j.salary,
                j.category,
                CASE WHEN usj.user_id IS NULL THEN 0 ELSE 1 END AS isSaved,
                CASE WHEN uaj.user_id IS NULL THEN 0 ELSE 1 END AS isApplied
            FROM jobs j
            LEFT JOIN user_saved_jobs usj
                ON usj.job_id = j.id AND usj.user_id = ?
            LEFT JOIN user_applied_jobs uaj
                ON uaj.job_id = j.id AND uaj.user_id = ?
            LEFT JOIN companies c
                ON LOWER(c.name) = LOWER(j.company)
            ORDER BY j.id DESC
            `;

        const [rows] = await pool.execute(sql, [userId, userId]);

        return res.status(200).json({
            success: true,
            data: rows,
        });
    } catch (err) {
        console.error('GET /jobs error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'KhÃ´ng thá»ƒ táº£i danh sÃ¡ch cÃ´ng viá»‡c',
        });
    }
});

app.post('/jobs/:id/save', requireAuth, async (req, res) => {
    const userId = req.authUser.id;
    const jobId = Number(req.params.id);
    const shouldSave = req.body?.saved !== false;

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID khÃ´ng há»£p lá»‡',
        });
    }

    try {
        const [jobRows] = await pool.execute('SELECT id FROM jobs WHERE id = ? LIMIT 1', [jobId]);
        if (!jobRows[0]) {
            return res.status(404).json({
                success: false,
                message: 'KhÃ´ng tÃ¬m tháº¥y cÃ´ng viá»‡c',
            });
        }

        if (shouldSave) {
            await pool.execute(
                'INSERT IGNORE INTO user_saved_jobs (user_id, job_id) VALUES (?, ?)',
                [userId, jobId]
            );
        } else {
            await pool.execute(
                'DELETE FROM user_saved_jobs WHERE user_id = ? AND job_id = ?',
                [userId, jobId]
            );
        }

        return res.status(200).json({
            success: true,
            message: shouldSave ? 'ÄÃ£ lÆ°u cÃ´ng viá»‡c' : 'ÄÃ£ bá» lÆ°u cÃ´ng viá»‡c',
            data: {
                jobId,
                saved: shouldSave,
            },
        });
    } catch (err) {
        console.error('POST /jobs/:id/save error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'KhÃ´ng thá»ƒ cáº­p nháº­t tráº¡ng thÃ¡i lÆ°u cÃ´ng viá»‡c',
        });
    }
});

app.post('/jobs/:id/apply', requireAuth, async (req, res) => {
    const userId = req.authUser.id;
    const jobId = Number(req.params.id);

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID khÃ´ng há»£p lá»‡',
        });
    }

    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';
        const logoColumn = jobsSchemaMode === 'legacy' ? "'💼'" : 'company_logo';
        const [jobRows] = await pool.execute(
            `SELECT id, ${companyColumn} AS company_name, ${logoColumn} AS company_logo FROM jobs WHERE id = ? LIMIT 1`,
            [jobId]
        );
        if (!jobRows[0]) {
            return res.status(404).json({
                success: false,
                message: 'KhÃ´ng tÃ¬m tháº¥y cÃ´ng viá»‡c',
            });
        }

        const companyName = String(jobRows[0].company_name || '').trim();
        if (companyName) {
            const [existingConversations] = await pool.execute(
                'SELECT id FROM conversations WHERE user_id = ? AND company_name = ? LIMIT 1',
                [userId, companyName]
            );

            if (!existingConversations[0]) {
                await pool.execute(
                    `
                    INSERT INTO conversations (user_id, company_name, job_id, last_message_at)
                    VALUES (?, ?, ?, NOW())
                `,
                    [userId, companyName, jobId]
                );

                const [conversationRows] = await pool.execute(
                    'SELECT id FROM conversations WHERE user_id = ? AND company_name = ? ORDER BY id DESC LIMIT 1',
                    [userId, companyName]
                );

                const conversationId = Number(conversationRows[0]?.id || 0);
                if (conversationId) {
                    await pool.execute(
                        `
                        INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read)
                        VALUES (?, 'recruiter', NULL, ?, 0)
                    `,
                        [
                            conversationId,
                            `Chào bạn, ${companyName} đã nhận hồ sơ. Bạn có thể giới thiệu ngắn về kinh nghiệm gần đây không?`,
                        ]
                    );
                }
            }
        }

        const [existingApplications] = await pool.execute(
            'SELECT id, status FROM applications WHERE user_id = ? AND job_id = ? LIMIT 1',
            [userId, jobId]
        );

        let applicationId = Number(existingApplications[0]?.id || 0);
        const previousStatus = existingApplications[0]?.status || null;

        if (!applicationId) {
            const [insertResult] = await pool.execute(
                'INSERT INTO applications (user_id, job_id, status) VALUES (?, ?, ?)',
                [userId, jobId, 'pending']
            );
            applicationId = Number(insertResult.insertId || 0);

            if (applicationId) {
                await pool.execute(
                    `
                    INSERT INTO application_status_history (
                        application_id,
                        old_status,
                        new_status,
                        note_text,
                        changed_by_user_id
                    )
                    VALUES (?, NULL, ?, ?, ?)
                    `,
                    [applicationId, 'pending', 'Đơn ứng tuyển đã được gửi', userId]
                );
            }
        } else if (previousStatus === 'withdrawn') {
            await pool.execute(
                'UPDATE applications SET status = ?, updated_at = NOW() WHERE id = ?',
                ['pending', applicationId]
            );
            await pool.execute(
                `
                INSERT INTO application_status_history (
                    application_id,
                    old_status,
                    new_status,
                    note_text,
                    changed_by_user_id
                )
                VALUES (?, ?, ?, ?, ?)
                `,
                [applicationId, 'withdrawn', 'pending', 'Đã gửi lại đơn ứng tuyển', userId]
            );
        }

        await pool.execute(
            'INSERT IGNORE INTO user_applied_jobs (user_id, job_id, status) VALUES (?, ?, ?)',
            [userId, jobId, 'submitted']
        );

        return res.status(200).json({
            success: true,
            message: 'á»¨ng tuyá»ƒn thÃ nh cÃ´ng',
            data: {
                jobId,
            },
        });
    } catch (err) {
        console.error('POST /jobs/:id/apply error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'KhÃ´ng thá»ƒ á»©ng tuyá»ƒn cÃ´ng viá»‡c',
        });
    }
});

app.get('/applications', requireAuth, async (req, res) => {
    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company';
        const logoColumn = jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo';
        const salaryColumn = jobsSchemaMode === 'legacy'
            ? `
                CASE
                    WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                    WHEN j.salary_min IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                    ELSE 'Thỏa thuận'
                END
            `
            : 'j.salary';
        const categoryColumn = jobsSchemaMode === 'legacy' ? 'COALESCE(j.level_name, j.employment_type, \"Khác\")' : 'j.category';
        const normalizedCategoryColumn = jobsSchemaMode === 'legacy' ? "COALESCE(j.level_name, j.employment_type, 'Khác')" : 'j.category';

        const [rows] = await pool.execute(
            `
            SELECT
                a.id AS applicationId,
                a.job_id AS jobId,
                ${logoColumn} AS companyLogo,
                j.title,
                ${companyColumn} AS company,
                j.location,
                ${salaryColumn} AS salary,
                ${normalizedCategoryColumn} AS category,
                a.status,
                a.applied_at AS appliedAt,
                a.updated_at AS updatedAt
            FROM applications a
            INNER JOIN jobs j ON j.id = a.job_id
            WHERE a.user_id = ?
            ORDER BY a.updated_at DESC, a.id DESC
            `,
            [req.authUser.id]
        );

        return res.status(200).json({
            success: true,
            data: rows,
        });
    } catch (err) {
        console.error('GET /applications error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải đơn ứng tuyển',
        });
    }
});

app.get('/applications/:jobId', requireAuth, async (req, res) => {
    const jobId = Number(req.params.jobId);

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID không hợp lệ',
        });
    }

    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company';
        const logoColumn = jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo';
        const salaryColumn = jobsSchemaMode === 'legacy'
            ? `
                CASE
                    WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                    WHEN j.salary_min IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                    ELSE 'Thỏa thuận'
                END
            `
            : 'j.salary';
        const normalizedCategoryColumn = jobsSchemaMode === 'legacy' ? "COALESCE(j.level_name, j.employment_type, 'Khác')" : 'j.category';

        const [rows] = await pool.execute(
            `
            SELECT
                a.id AS applicationId,
                a.job_id AS jobId,
                ${logoColumn} AS companyLogo,
                j.title,
                ${companyColumn} AS company,
                j.location,
                ${salaryColumn} AS salary,
                ${normalizedCategoryColumn} AS category,
                a.status,
                a.applied_at AS appliedAt,
                a.updated_at AS updatedAt
            FROM applications a
            INNER JOIN jobs j ON j.id = a.job_id
            WHERE a.user_id = ? AND a.job_id = ?
            LIMIT 1
            `,
            [req.authUser.id, jobId]
        );

        if (!rows[0]) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy đơn ứng tuyển',
            });
        }

        return res.status(200).json({
            success: true,
            data: rows[0],
        });
    } catch (err) {
        console.error('GET /applications/:jobId error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải chi tiết đơn ứng tuyển',
        });
    }
});

app.get('/applications/:jobId/timeline', requireAuth, async (req, res) => {
    const jobId = Number(req.params.jobId);

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID không hợp lệ',
        });
    }

    try {
        const [applicationRows] = await pool.execute(
            `
            SELECT
                a.id,
                a.user_id,
                a.job_id,
                a.status,
                a.applied_at,
                a.updated_at,
                ${jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company'} AS company_name,
                ${jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo'} AS company_logo,
                j.title,
                j.location,
                ${jobsSchemaMode === 'legacy'
                    ? `
                        CASE
                            WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                                THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                            WHEN j.salary_min IS NOT NULL
                                THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                            ELSE 'Thỏa thuận'
                        END
                    `
                    : 'j.salary'} AS salary,
                ${jobsSchemaMode === 'legacy' ? "COALESCE(j.level_name, j.employment_type, 'Khác')" : 'j.category'} AS category
            FROM applications a
            INNER JOIN jobs j ON j.id = a.job_id
            WHERE a.user_id = ? AND a.job_id = ?
            LIMIT 1
            `,
            [req.authUser.id, jobId]
        );

        const application = applicationRows[0];
        if (!application) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy đơn ứng tuyển',
            });
        }

        const [historyRows] = await pool.execute(
            `
            SELECT
                old_status AS oldStatus,
                new_status AS newStatus,
                note_text AS noteText,
                changed_at AS changedAt
            FROM application_status_history
            WHERE application_id = ?
            ORDER BY changed_at ASC, id ASC
            `,
            [application.id]
        );

        const timeline = buildApplicationTimelineRows(application, historyRows);

        return res.status(200).json({
            success: true,
            data: {
                application: {
                    applicationId: application.id,
                    jobId: application.job_id,
                    companyLogo: application.company_logo,
                    title: application.title,
                    company: application.company_name,
                    location: application.location,
                    salary: application.salary,
                    category: application.category,
                    status: application.status,
                    appliedAt: application.applied_at,
                    updatedAt: application.updated_at,
                },
                timeline,
            },
        });
    } catch (err) {
        console.error('GET /applications/:jobId/timeline error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải dòng thời gian ứng tuyển',
        });
    }
});

app.get('/applications/:jobId/insight', requireAuth, async (req, res) => {
    const jobId = Number(req.params.jobId);

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID không hợp lệ',
        });
    }

    try {
        const [applicationRows] = await pool.execute(
            `
            SELECT id, user_id, job_id
            FROM applications
            WHERE user_id = ? AND job_id = ?
            LIMIT 1
            `,
            [req.authUser.id, jobId]
        );

        const application = applicationRows[0];
        if (!application) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy đơn ứng tuyển',
            });
        }

        const insightResult = await getApplicationInsight(pool, application.user_id, application.job_id);
        if (!insightResult) {
            return res.status(404).json({
                success: false,
                message: 'Không thể tạo gợi ý AI cho đơn này',
            });
        }

        return res.status(200).json({
            success: true,
            data: insightResult,
        });
    } catch (err) {
        console.error('GET /applications/:jobId/insight error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải gợi ý AI',
        });
    }
});

app.patch('/applications/:jobId/withdraw', requireAuth, async (req, res) => {
    const jobId = Number(req.params.jobId);

    if (!Number.isInteger(jobId) || jobId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Job ID không hợp lệ',
        });
    }

    const connection = await pool.getConnection();

    try {
        const [applicationRows] = await connection.query(
            `
            SELECT id, user_id, job_id, status
            FROM applications
            WHERE user_id = ? AND job_id = ?
            LIMIT 1
            `,
            [req.authUser.id, jobId]
        );

        const application = applicationRows[0];
        if (!application) {
            connection.release();
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy đơn ứng tuyển',
            });
        }

        const currentStatus = normalizeApplicationStatus(application.status);
        if (currentStatus === 'withdrawn') {
            connection.release();
            return res.status(200).json({
                success: true,
                message: 'Đơn đã ở trạng thái rút trước đó',
            });
        }

        await writeApplicationStatusChange(
            connection,
            application,
            'withdrawn',
            'Ứng viên đã rút đơn ứng tuyển',
            req.authUser.id
        );

        connection.release();

        return res.status(200).json({
            success: true,
            message: 'Đã rút đơn ứng tuyển',
        });
    } catch (err) {
        connection.release();
        console.error('PATCH /applications/:jobId/withdraw error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể rút đơn ứng tuyển',
        });
    }
});

app.get('/interview-schedules', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `
            SELECT
                s.id AS scheduleId,
                s.application_id AS applicationId,
                s.job_id AS jobId,
                s.scheduled_date AS scheduledDate,
                s.scheduled_time AS scheduledTime,
                s.timezone,
                s.location,
                s.meeting_link AS meetingLink,
                s.notes,
                s.status,
                s.created_at AS createdAt,
                s.updated_at AS updatedAt,
                a.status AS applicationStatus,
                j.title,
                ${jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company'} AS company,
                ${jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo'} AS companyLogo
            FROM interview_schedules s
            INNER JOIN applications a ON a.id = s.application_id
            INNER JOIN jobs j ON j.id = s.job_id
            WHERE s.user_id = ?
            ORDER BY s.scheduled_date ASC, s.scheduled_time ASC, s.id ASC
            `,
            [req.authUser.id]
        );

        return res.status(200).json({
            success: true,
            data: rows,
        });
    } catch (err) {
        console.error('GET /interview-schedules error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải lịch phỏng vấn',
        });
    }
});

app.post('/interview-schedules', requireAuth, async (req, res) => {
    const jobId = Number(req.body?.jobId);
    const scheduledDate = String(req.body?.scheduledDate || '').trim();
    const scheduledTime = String(req.body?.scheduledTime || '').trim();
    const timezone = String(req.body?.timezone || '').trim();
    const location = String(req.body?.location || '').trim();
    const meetingLink = String(req.body?.meetingLink || '').trim();
    const notes = String(req.body?.notes || '').trim();

    if (!Number.isInteger(jobId) || jobId <= 0 || !scheduledDate || !scheduledTime) {
        return res.status(400).json({
            success: false,
            message: 'Vui lòng chọn công việc, ngày và giờ phỏng vấn',
        });
    }

    const connection = await pool.getConnection();

    try {
        const [applicationRows] = await connection.query(
            `
            SELECT id, user_id, job_id, status
            FROM applications
            WHERE user_id = ? AND job_id = ?
            LIMIT 1
            `,
            [req.authUser.id, jobId]
        );

        const application = applicationRows[0];
        if (!application) {
            connection.release();
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy đơn ứng tuyển',
            });
        }

        await connection.query(
            `
            INSERT INTO interview_schedules (
                application_id,
                user_id,
                job_id,
                scheduled_date,
                scheduled_time,
                timezone,
                location,
                meeting_link,
                notes,
                status
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'scheduled')
            ON DUPLICATE KEY UPDATE
                scheduled_date = VALUES(scheduled_date),
                scheduled_time = VALUES(scheduled_time),
                timezone = VALUES(timezone),
                location = VALUES(location),
                meeting_link = VALUES(meeting_link),
                notes = VALUES(notes),
                status = 'rescheduled',
                updated_at = NOW()
            `,
            [
                application.id,
                req.authUser.id,
                jobId,
                scheduledDate,
                scheduledTime,
                timezone || null,
                location || null,
                meetingLink || null,
                notes || null,
            ]
        );

        if (getApplicationStatusRank(application.status) < getApplicationStatusRank('interview')) {
            await writeApplicationStatusChange(
                connection,
                application,
                'interview',
                buildAutoApplicationNote('interview', `Đã đặt lịch phỏng vấn ${scheduledDate} ${scheduledTime}`),
                req.authUser.id
            );
        }

        const [scheduleRows] = await connection.query(
            `
            SELECT
                s.id AS scheduleId,
                s.application_id AS applicationId,
                s.job_id AS jobId,
                s.scheduled_date AS scheduledDate,
                s.scheduled_time AS scheduledTime,
                s.timezone,
                s.location,
                s.meeting_link AS meetingLink,
                s.notes,
                s.status,
                s.created_at AS createdAt,
                s.updated_at AS updatedAt,
                a.status AS applicationStatus,
                j.title,
                ${jobsSchemaMode === 'legacy' ? 'j.company_name' : 'j.company'} AS company,
                ${jobsSchemaMode === 'legacy' ? "'💼'" : 'j.company_logo'} AS companyLogo
            FROM interview_schedules s
            INNER JOIN applications a ON a.id = s.application_id
            INNER JOIN jobs j ON j.id = s.job_id
            WHERE s.application_id = ?
            LIMIT 1
            `,
            [application.id]
        );

        connection.release();

        return res.status(200).json({
            success: true,
            data: scheduleRows[0],
        });
    } catch (err) {
        connection.release();
        console.error('POST /interview-schedules error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể lưu lịch phỏng vấn',
        });
    }
});

app.get('/dashboard/stats', requireAuth, async (req, res) => {
    const userId = req.authUser.id;

    try {
        const [savedRows] = await pool.execute(
            'SELECT COUNT(*) AS total FROM user_saved_jobs WHERE user_id = ?',
            [userId]
        );
        const [appliedRows] = await pool.execute(
            'SELECT COUNT(*) AS total FROM user_applied_jobs WHERE user_id = ?',
            [userId]
        );

        const savedJobs = Number(savedRows[0]?.total || 0);
        const appliedJobs = Number(appliedRows[0]?.total || 0);
        const profileCompleteness = buildProfileCompleteness(req.authUser);

        return res.status(200).json({
            success: true,
            data: {
                savedJobs,
                appliedJobs,
                profileCompleteness,
            },
        });
    } catch (err) {
        console.error('GET /dashboard/stats error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'KhÃ´ng thá»ƒ táº£i dashboard stats',
        });
    }
});

app.get('/jobs/search', requireAuth, async (req, res) => {
    try {
        const userId = req.authUser.id;
        const keyword = String(req.query.keyword || '').trim().toLowerCase();
        const location = String(req.query.location || '').trim().toLowerCase();
        const salary = String(req.query.salary || '').trim().toLowerCase();
        const category = String(req.query.category || '').trim().toLowerCase();
        const experience = String(req.query.experience || '').trim().toLowerCase();
        const employmentTypes = String(req.query.employmentTypes || '')
            .split(',')
            .map((value) => value.trim().toLowerCase())
            .filter(Boolean);
        const minSalary = Number.parseFloat(String(req.query.minSalary || '').trim());
        const maxSalary = Number.parseFloat(String(req.query.maxSalary || '').trim());

        const sql = jobsSchemaMode === 'legacy'
            ? `
            SELECT
                j.id,
                COALESCE(c.id, 0) AS companyId,
                '💼' AS companyLogo,
                j.title,
                j.company_name AS company,
                COALESCE(j.location, 'Không rõ') AS location,
                CASE
                    WHEN j.salary_min IS NOT NULL AND j.salary_max IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' - ', FORMAT(j.salary_max, 0), ' VND')
                    WHEN j.salary_min IS NOT NULL
                        THEN CONCAT(FORMAT(j.salary_min, 0), ' VND+')
                    ELSE 'Thỏa thuận'
                END AS salary,
                COALESCE(j.level_name, j.employment_type, 'Khác') AS category,
                j.employment_type AS employmentType,
                CASE WHEN usj.user_id IS NULL THEN 0 ELSE 1 END AS isSaved,
                CASE WHEN uaj.user_id IS NULL THEN 0 ELSE 1 END AS isApplied
            FROM jobs j
            LEFT JOIN user_saved_jobs usj
                ON usj.job_id = j.id AND usj.user_id = ?
            LEFT JOIN user_applied_jobs uaj
                ON uaj.job_id = j.id AND uaj.user_id = ?
            LEFT JOIN companies c
                ON LOWER(c.name) = LOWER(j.company_name)
            WHERE j.is_active = 1
            ORDER BY j.published_at DESC, j.id DESC
            `
            : `
            SELECT
                j.id,
                COALESCE(c.id, 0) AS companyId,
                j.company_logo AS companyLogo,
                j.title,
                j.company,
                j.location,
                j.salary,
                j.category,
                NULL AS employmentType,
                CASE WHEN usj.user_id IS NULL THEN 0 ELSE 1 END AS isSaved,
                CASE WHEN uaj.user_id IS NULL THEN 0 ELSE 1 END AS isApplied
            FROM jobs j
            LEFT JOIN user_saved_jobs usj
                ON usj.job_id = j.id AND usj.user_id = ?
            LEFT JOIN user_applied_jobs uaj
                ON uaj.job_id = j.id AND uaj.user_id = ?
            LEFT JOIN companies c
                ON LOWER(c.name) = LOWER(j.company)
            ORDER BY j.id DESC
            `;

        const [rows] = await pool.execute(sql, [userId, userId]);

        const normalizeSalaryBounds = (salaryText) => {
            const raw = String(salaryText || '').toLowerCase().trim();
            const matches = raw.match(/\d[\d.,]*/g);
            if (!matches || matches.length === 0) {
                return null;
            }

            const numbers = matches
                .map((match) => {
                    const cleaned = String(match).replace(/[,\.](?=\d{3}(\D|$))/g, '');
                    const normalized = cleaned.replace(',', '.');
                    return Number.parseFloat(normalized);
                })
                .filter((value) => Number.isFinite(value));

            if (numbers.length === 0) {
                return null;
            }

            const normalized = numbers.some((value) => value > 1000)
                ? numbers.map((value) => value / 1000000)
                : numbers;

            const isPlus = raw.includes('+');
            return {
                min: normalized[0],
                max: isPlus ? Number.POSITIVE_INFINITY : (normalized[1] ?? normalized[0]),
            };
        };

        const normalizeLocationToken = (value) => {
            const token = String(value || '').toLowerCase().trim();
            if (!token) return '';
            if (token === 'tp.hcm' || token === 'tp hcm' || token === 'hcm') {
                return 'hồ chí minh';
            }
            if (token === 'ho chi minh') {
                return 'hồ chí minh';
            }
            return token;
        };

        const salaryFilterByLabel = normalizeSalaryBounds(salary);
        const hasSalaryFilter = Number.isFinite(minSalary) || Number.isFinite(maxSalary) || Boolean(salaryFilterByLabel);

        const experienceMatches = (rowText, experienceText) => {
            if (!experienceText) return true;
            const normalizedText = String(rowText || '').toLowerCase();

            if (experienceText === 'không yêu cầu' || experienceText === '0-1 năm') {
                return normalizedText.includes('junior') ||
                    normalizedText.includes('fresher') ||
                    normalizedText.includes('intern') ||
                    normalizedText.includes('entry');
            }

            if (experienceText === '1-3 năm') {
                return normalizedText.includes('mid') || normalizedText.includes('junior');
            }

            if (experienceText === '3-5 năm' || experienceText === '5+ năm') {
                return normalizedText.includes('senior') ||
                    normalizedText.includes('lead') ||
                    normalizedText.includes('manager') ||
                    normalizedText.includes('principal');
            }

            return normalizedText.includes(experienceText);
        };

        const filteredRows = rows.filter((row) => {
            const title = String(row.title || '').toLowerCase();
            const company = String(row.company || '').toLowerCase();
            const rowLocation = normalizeLocationToken(row.location || '');
            const rowSalary = String(row.salary || '').toLowerCase();
            const rowCategory = String(row.category || '').toLowerCase();
            const rowEmploymentType = String(row.employmentType || '').toLowerCase();
            const rowExperienceText = `${title} ${rowCategory}`;

            if (keyword && ![title, company, rowLocation, rowCategory].some((text) => text.includes(keyword))) {
                return false;
            }

            const normalizedLocationFilter = normalizeLocationToken(location);
            if (normalizedLocationFilter && normalizedLocationFilter !== 'toàn quốc' && !rowLocation.includes(normalizedLocationFilter)) {
                return false;
            }

            if (category && !rowCategory.includes(category)) {
                return false;
            }

            if (!experienceMatches(rowExperienceText, experience)) {
                return false;
            }

            if (employmentTypes.length > 0 && !employmentTypes.includes(rowEmploymentType)) {
                return false;
            }

            if (hasSalaryFilter) {
                const salaryBounds = normalizeSalaryBounds(row.salary);
                if (!salaryBounds) {
                    return false;
                }

                const filterMin = Number.isFinite(minSalary)
                    ? minSalary
                    : (salaryFilterByLabel?.min ?? salaryBounds.min);
                const filterMax = Number.isFinite(maxSalary)
                    ? maxSalary
                    : (salaryFilterByLabel?.max ?? salaryBounds.max);

                if (salaryBounds.max < filterMin || salaryBounds.min > filterMax) {
                    return false;
                }
            }

            return true;
        });

        return res.status(200).json({
            success: true,
            data: filteredRows,
        });
    } catch (err) {
        console.error('GET /jobs/search error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tìm kiếm công việc',
        });
    }
});

app.get('/companies/list', requireAuth, async (req, res) => {
    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';
        const activeWhere = jobsSchemaMode === 'legacy' ? 'AND j.is_active = 1' : '';

        const [rows] = await pool.execute(
            `
            SELECT DISTINCT
                c.id,
                c.name,
                c.logo,
                c.industry,
                c.location,
                (
                    SELECT COUNT(*)
                    FROM jobs j
                    WHERE LOWER(j.${companyColumn}) = LOWER(c.name)
                    ${activeWhere}
                ) AS jobCount,
                (
                    SELECT COALESCE(AVG(cr.rating), 0)
                    FROM company_reviews cr
                    WHERE cr.company_id = c.id
                ) AS averageRating,
                (
                    SELECT COUNT(*)
                    FROM company_followers cf
                    WHERE cf.company_id = c.id
                ) AS followerCount,
                EXISTS(
                    SELECT 1
                    FROM company_followers uf
                    WHERE uf.company_id = c.id AND uf.user_id = ?
                    LIMIT 1
                ) AS isFollowing
            FROM companies c
            WHERE (
                SELECT COUNT(*)
                FROM jobs j
                WHERE LOWER(j.${companyColumn}) = LOWER(c.name)
                ${activeWhere}
            ) > 0
            ORDER BY c.name
            `,
            [req.authUser.id]
        );

        const formattedRows = rows.map((row) => ({
            id: Number(row.id),
            name: row.name,
            logo: row.logo || '🏢',
            industry: row.industry || '',
            location: row.location || '',
            jobCount: Number(row.jobCount || 0),
            averageRating: Number(row.averageRating || 0),
            followerCount: Number(row.followerCount || 0),
            isFollowing: Boolean(Number(row.isFollowing || 0)),
        }));

        return res.status(200).json({
            success: true,
            data: formattedRows,
        });
    } catch (err) {
        console.error('GET /companies/list error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải danh sách công ty',
        });
    }
});

app.get('/companies/:id/profile', requireAuth, async (req, res) => {
    const companyId = Number(req.params.id);
    if (!Number.isInteger(companyId) || companyId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Company ID không hợp lệ',
        });
    }

    try {
        const companyColumn = jobsSchemaMode === 'legacy' ? 'company_name' : 'company';
        const activeWhere = jobsSchemaMode === 'legacy' ? 'AND j.is_active = 1' : '';

        const [rows] = await pool.execute(
            `
            SELECT
                c.id,
                c.name,
                c.logo,
                c.industry,
                c.company_size AS companySize,
                c.location,
                c.website,
                c.contact_email AS contactEmail,
                c.description,
                (
                    SELECT COUNT(*)
                    FROM jobs j
                    WHERE LOWER(j.${companyColumn}) = LOWER(c.name)
                    ${activeWhere}
                ) AS jobCount,
                (
                    SELECT COALESCE(AVG(cr.rating), 0)
                    FROM company_reviews cr
                    WHERE cr.company_id = c.id
                ) AS averageRating,
                (
                    SELECT COUNT(*)
                    FROM company_reviews cr
                    WHERE cr.company_id = c.id
                ) AS reviewCount,
                (
                    SELECT COUNT(*)
                    FROM company_followers cf
                    WHERE cf.company_id = c.id
                ) AS followerCount,
                EXISTS(
                    SELECT 1
                    FROM company_followers uf
                    WHERE uf.company_id = c.id AND uf.user_id = ?
                    LIMIT 1
                ) AS isFollowing
            FROM companies c
            WHERE c.id = ?
            LIMIT 1
            `,
            [req.authUser.id, companyId]
        );

        const row = rows[0];
        if (!row) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy công ty',
            });
        }

        return res.status(200).json({
            success: true,
            data: {
                id: Number(row.id),
                name: row.name,
                logo: row.logo || '🏢',
                industry: row.industry || '',
                companySize: row.companySize || '',
                location: row.location || '',
                website: row.website || '',
                contactEmail: row.contactEmail || '',
                description: row.description || '',
                jobCount: Number(row.jobCount || 0),
                averageRating: Number(row.averageRating || 0),
                reviewCount: Number(row.reviewCount || 0),
                followerCount: Number(row.followerCount || 0),
                isFollowing: Boolean(Number(row.isFollowing || 0)),
            },
        });
    } catch (err) {
        console.error('GET /companies/:id/profile error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải hồ sơ công ty',
        });
    }
});

app.post('/companies/:id/follow', requireAuth, async (req, res) => {
    const companyId = Number(req.params.id);
    const shouldFollow = req.body?.follow !== false;

    if (!Number.isInteger(companyId) || companyId <= 0) {
        return res.status(400).json({
            success: false,
            message: 'Company ID không hợp lệ',
        });
    }

    try {
        const [companyRows] = await pool.execute(
            'SELECT id FROM companies WHERE id = ? LIMIT 1',
            [companyId]
        );

        if (!companyRows[0]) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy công ty',
            });
        }

        if (shouldFollow) {
            await pool.execute(
                'INSERT IGNORE INTO company_followers (company_id, user_id) VALUES (?, ?)',
                [companyId, req.authUser.id]
            );
        } else {
            await pool.execute(
                'DELETE FROM company_followers WHERE company_id = ? AND user_id = ?',
                [companyId, req.authUser.id]
            );
        }

        const [rows] = await pool.execute(
            'SELECT COUNT(*) AS total FROM company_followers WHERE company_id = ?',
            [companyId]
        );

        return res.status(200).json({
            success: true,
            data: {
                companyId,
                isFollowing: shouldFollow,
                followerCount: Number(rows[0]?.total || 0),
            },
        });
    } catch (err) {
        console.error('POST /companies/:id/follow error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể cập nhật theo dõi công ty',
        });
    }
});

app.get('/saved-searches', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `
            SELECT
                id,
                name,
                keyword,
                location,
                category,
                salary_range AS salaryRange,
                notify_on_new_job AS notifyOnNewJob,
                created_at AS createdAt
            FROM saved_searches
            WHERE user_id = ?
            ORDER BY id DESC
            `,
            [req.authUser.id]
        );

        return res.status(200).json({
            success: true,
            data: rows,
        });
    } catch (err) {
        console.error('GET /saved-searches error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải tìm kiếm đã lưu',
        });
    }
});

app.post('/saved-searches', requireAuth, async (req, res) => {
    try {
        const userId = req.authUser.id;
        const name = String(req.body?.name || '').trim();
        const keyword = String(req.body?.keyword || '').trim() || null;
        const location = String(req.body?.location || '').trim() || null;
        const category = String(req.body?.category || '').trim() || null;
        const salaryRange = String(req.body?.salaryRange || '').trim() || null;
        const notifyOnNewJob = req.body?.notifyOnNewJob !== false;

        if (!name) {
            return res.status(400).json({
                success: false,
                message: 'Vui lòng nhập tên tìm kiếm',
            });
        }

        await pool.execute(
            `
            INSERT INTO saved_searches (user_id, name, keyword, location, category, salary_range, notify_on_new_job)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            `,
            [userId, name, keyword, location, category, salaryRange, notifyOnNewJob ? 1 : 0]
        );

        return res.status(201).json({
            success: true,
            message: 'Đã lưu tìm kiếm',
        });
    } catch (err) {
        console.error('POST /saved-searches error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể lưu tìm kiếm',
        });
    }
});

app.delete('/saved-searches/:id', requireAuth, async (req, res) => {
    try {
        const searchId = Number(req.params.id);
        if (!Number.isInteger(searchId) || searchId <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã tìm kiếm không hợp lệ',
            });
        }

        const [result] = await pool.execute(
            'DELETE FROM saved_searches WHERE id = ? AND user_id = ?',
            [searchId, req.authUser.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy tìm kiếm đã lưu',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Đã xóa tìm kiếm đã lưu',
        });
    } catch (err) {
        console.error('DELETE /saved-searches/:id error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể xóa tìm kiếm đã lưu',
        });
    }
});

app.get('/support/tickets', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.execute(
            `
            SELECT
                id,
                category,
                subject,
                message,
                status,
                created_at AS createdAt
            FROM support_tickets
            WHERE user_id = ?
            ORDER BY id DESC
            `,
            [req.authUser.id]
        );

        return res.status(200).json({
            success: true,
            data: rows,
        });
    } catch (err) {
        console.error('GET /support/tickets error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải yêu cầu hỗ trợ',
        });
    }
});

app.post('/support/tickets', requireAuth, async (req, res) => {
    try {
        const userId = req.authUser.id;
        const category = String(req.body?.category || 'general').trim();
        const subject = String(req.body?.subject || '').trim();
        const message = String(req.body?.message || '').trim();

        if (!subject || !message) {
            return res.status(400).json({
                success: false,
                message: 'Vui lòng nhập tiêu đề và nội dung',
            });
        }

        await pool.execute(
            `
            INSERT INTO support_tickets (user_id, category, subject, message)
            VALUES (?, ?, ?, ?)
            `,
            [userId, category, subject, message]
        );

        return res.status(201).json({
            success: true,
            message: 'Đã gửi yêu cầu hỗ trợ',
        });
    } catch (err) {
        console.error('POST /support/tickets error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể gửi yêu cầu hỗ trợ',
        });
    }
});
app.get('/messages/conversations', requireAuth, async (req, res) => {
    try {
        const userId = req.authUser.id;
        const archived = String(req.query?.archived || '').toLowerCase() === '1' || String(req.query?.archived || '').toLowerCase() === 'true';

        const fetchConversations = async () => {
            const [rows] = await pool.execute(
            `
            SELECT
                id,
                company_name,
                is_muted,
                is_archived,
                (
                    SELECT m.message_text
                    FROM messages m
                    WHERE m.conversation_id = conversations.id
                    ORDER BY m.sent_at DESC
                    LIMIT 1
                ) AS last_message,
                (
                    SELECT COUNT(*)
                    FROM messages m
                    WHERE m.conversation_id = conversations.id
                        AND m.sender_type = 'recruiter'
                        AND m.is_read = 0
                ) AS unread_count,
                CASE
                    WHEN last_message_at IS NULL THEN DATE_FORMAT(created_at, '%H:%i')
                    WHEN DATEDIFF(CURDATE(), DATE(last_message_at)) = 0 THEN DATE_FORMAT(last_message_at, '%H:%i')
                    WHEN DATEDIFF(CURDATE(), DATE(last_message_at)) = 1 THEN 'Hôm qua'
                    ELSE DATE_FORMAT(last_message_at, '%d/%m')
                END AS last_message_time
            FROM conversations
            WHERE user_id = ? AND is_archived = ?
            ORDER BY last_message_at DESC, created_at DESC
        `,
            [userId, archived ? 1 : 0]
        );
            return rows;
        };

        let rows = await fetchConversations();

        if (!archived && !rows.length) {
            const [jobs] = await pool.execute('SELECT id FROM jobs ORDER BY id ASC LIMIT 3');
            const jobIds = jobs.map((job) => Number(job.id));

            await pool.execute(
                `
                INSERT INTO conversations (user_id, company_name, job_id, last_message_at)
                VALUES (?, 'Flutter Studio', ?, NOW()), (?, 'Creative Lab', ?, NOW()), (?, 'Tech Vision', ?, NOW())
            `,
                [
                    userId,
                    jobIds[0] || null,
                    userId,
                    jobIds[1] || null,
                    userId,
                    jobIds[2] || null,
                ]
            );

            const [newConversations] = await pool.execute(
                'SELECT id, company_name FROM conversations WHERE user_id = ? ORDER BY id DESC LIMIT 3',
                [userId]
            );

            for (const conversation of newConversations) {
                await pool.execute(
                    `
                    INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read)
                    VALUES (?, 'recruiter', NULL, ?, 0)
                `,
                    [
                        conversation.id,
                        `Chào bạn, ${conversation.company_name} đã nhận hồ sơ. Bạn có thể giới thiệu ngắn về kinh nghiệm gần đây không?`,
                    ]
                );
            }

            rows = await fetchConversations();
        }

        const data = rows.map((row) => ({
            id: String(row.id),
            company_name: row.company_name,
            avatar_label: String(row.company_name || '').trim().slice(0, 2).toUpperCase() || 'NA',
            is_online: true,
            is_muted: Boolean(row.is_muted),
            is_archived: Boolean(row.is_archived),
            unread_count: Number(row.unread_count || 0),
            last_message: row.last_message || '',
            last_message_time: row.last_message_time || '',
        }));

        return res.status(200).json({
            success: true,
            data,
        });
    } catch (err) {
        console.error('GET /messages/conversations error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải cuộc trò chuyện',
        });
    }
});

app.get('/messages/conversations/:conversationId', requireAuth, async (req, res) => {
    try {
        const conversationId = Number(req.params.conversationId);
        const userId = req.authUser.id;

        const [convRows] = await pool.execute(
            'SELECT id FROM conversations WHERE id = ? AND user_id = ? LIMIT 1',
            [conversationId, userId]
        );

        if (convRows.length === 0) {
            return res.status(403).json({
                success: false,
                message: 'Không có quyền truy cập',
            });
        }

        const [rows] = await pool.execute(
            `
            SELECT
                m.id,
                m.conversation_id,
                IFNULL(m.sender_user_id, 0) AS sender_id,
                CASE
                    WHEN m.sender_type = 'candidate' THEN ?
                    WHEN m.sender_type = 'recruiter' THEN c.company_name
                    ELSE 'Hệ thống'
                END AS sender_name,
                m.message_text AS text,
                m.sent_at AS timestamp,
                m.sender_type = 'candidate' AS is_me
            FROM messages m
            JOIN conversations c ON c.id = m.conversation_id
            WHERE conversation_id = ?
            ORDER BY m.sent_at ASC
        `,
            [req.authUser.full_name || 'Bạn', conversationId]
        );

        const data = rows.map((row) => ({
            id: String(row.id),
            conversation_id: String(row.conversation_id),
            sender_id: Number(row.sender_id),
            sender_name: row.sender_name,
            text: row.text,
            timestamp: row.timestamp,
            is_me: Boolean(row.is_me),
        }));

        return res.status(200).json({
            success: true,
            data,
        });
    } catch (err) {
        console.error('GET /messages/conversations/:conversationId error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể tải tin nhắn',
        });
    }
});

app.post('/messages/conversations/:conversationId/send', requireAuth, async (req, res) => {
    try {
        const conversationId = Number(req.params.conversationId);
        const userId = req.authUser.id;
        const text = String(req.body?.text || '').trim();

        if (!text) {
            return res.status(400).json({
                success: false,
                message: 'Tin nhắn không được để trống',
            });
        }

        const [convRows] = await pool.execute(
            'SELECT id, company_name FROM conversations WHERE id = ? AND user_id = ? LIMIT 1',
            [conversationId, userId]
        );

        if (convRows.length === 0) {
            return res.status(403).json({
                success: false,
                message: 'Không có quyền truy cập',
            });
        }

        const [result] = await pool.execute(
            'INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read) VALUES (?, ?, ?, ?, ?)',
            [conversationId, 'candidate', userId, text, 1]
        );

        const companyName = convRows[0].company_name || 'Nhà tuyển dụng';
        const autoReply = buildAutoRecruiterReply(text, companyName);

        const [replyResult] = await pool.execute(
            'INSERT INTO messages (conversation_id, sender_type, sender_user_id, message_text, is_read) VALUES (?, ?, ?, ?, ?)',
            [conversationId, 'recruiter', null, autoReply, 0]
        );

        await pool.execute('UPDATE conversations SET last_message_at = NOW() WHERE id = ?', [conversationId]);
        await runApplicationAutoStatusRules(pool, { conversationId });

        return res.status(200).json({
            success: true,
            data: {
                id: String(result.insertId),
                conversation_id: String(conversationId),
                sender_id: Number(userId),
                sender_name: req.authUser.full_name || 'You',
                text,
                timestamp: new Date().toISOString(),
                is_me: true,
            },
            aiReply: {
                id: String(replyResult.insertId),
                conversation_id: String(conversationId),
                sender_id: 0,
                sender_name: companyName,
                text: autoReply,
                timestamp: new Date().toISOString(),
                is_me: false,
            },
        });
    } catch (err) {
        console.error('POST /messages/conversations/:conversationId/send error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể gửi tin nhắn',
        });
    }
});

app.patch('/messages/conversations/:conversationId/mute', requireAuth, async (req, res) => {
    try {
        const conversationId = Number(req.params.conversationId);
        const userId = req.authUser.id;
        const muted = Boolean(req.body?.muted);

        const [result] = await pool.execute(
            'UPDATE conversations SET is_muted = ? WHERE id = ? AND user_id = ?',
            [muted ? 1 : 0, conversationId, userId]
        );

        if (!result.affectedRows) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy hội thoại',
            });
        }

        return res.status(200).json({
            success: true,
            data: {
                conversation_id: String(conversationId),
                is_muted: muted,
            },
        });
    } catch (err) {
        console.error('PATCH /messages/conversations/:conversationId/mute error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể cập nhật trạng thái thông báo',
        });
    }
});

app.patch('/messages/conversations/:conversationId/archive', requireAuth, async (req, res) => {
    try {
        const conversationId = Number(req.params.conversationId);
        const userId = req.authUser.id;
        const archived = Boolean(req.body?.archived);

        const [result] = await pool.execute(
            'UPDATE conversations SET is_archived = ? WHERE id = ? AND user_id = ?',
            [archived ? 1 : 0, conversationId, userId]
        );

        if (!result.affectedRows) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy hội thoại',
            });
        }

        return res.status(200).json({
            success: true,
            data: {
                conversation_id: String(conversationId),
                is_archived: archived,
            },
        });
    } catch (err) {
        console.error('PATCH /messages/conversations/:conversationId/archive error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể cập nhật trạng thái lưu trữ',
        });
    }
});

app.delete('/messages/conversations/:conversationId', requireAuth, async (req, res) => {
    try {
        const conversationId = Number(req.params.conversationId);
        const userId = req.authUser.id;

        const [result] = await pool.execute(
            'DELETE FROM conversations WHERE id = ? AND user_id = ?',
            [conversationId, userId]
        );

        if (!result.affectedRows) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy hội thoại',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Đã xóa hội thoại',
        });
    } catch (err) {
        console.error('DELETE /messages/conversations/:conversationId error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Không thể xóa hội thoại',
        });
    }
});

initDB().then(() => {
    app.listen(PORT, () => {
        console.log(`ðŸš€ Server Ä‘ang cháº¡y táº¡i: http://localhost:${PORT}`);
    });

    setInterval(() => {
        runApplicationAutoStatusRules(pool).catch((err) => {
            console.error('Auto application status update error:', err.message);
        });
    }, 5 * 60 * 1000);
});
