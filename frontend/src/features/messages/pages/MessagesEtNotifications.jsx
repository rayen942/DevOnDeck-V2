import { useEffect, useState } from 'react';
import { Bell, Inbox, Loader2, Mail, MailCheck } from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { getReceivedMessages, markMessageAsRead } from '../api/messageService.js';
import { getNotifications, markNotificationAsRead } from '../../notifications/api/notificationService.js';

function formatDate(value) {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? value
    : new Intl.DateTimeFormat('fr-FR', { dateStyle: 'medium', timeStyle: 'short' }).format(date);
}

export default function MessagesEtNotifications() {
  const [messages, setMessages] = useState([]);
  const [notifications, setNotifications] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [actionError, setActionError] = useState('');
  const [updatingId, setUpdatingId] = useState(null);
  const [updatingMessageId, setUpdatingMessageId] = useState(null);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    Promise.all([
      getReceivedMessages({ signal: controller.signal }),
      getNotifications({ signal: controller.signal }),
    ])
      .then(([receivedMessages, receivedNotifications]) => {
        if (controller.signal.aborted) return;
        setMessages(receivedMessages);
        setNotifications(receivedNotifications);
      })
      .catch((loadError) => {
        if (controller.signal.aborted || loadError?.name === 'AbortError') return;
        setError(loadError.message || 'Impossible de charger vos messages et notifications.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, []);

  async function handleMarkAsRead(notificationId) {
    setUpdatingId(notificationId);
    setActionError('');
    try {
      const updatedNotification = await markNotificationAsRead(notificationId);
      setNotifications((current) =>
        current.map((notification) =>
          notification.id === notificationId ? updatedNotification : notification,
        ),
      );
    } catch (markError) {
      setActionError(markError.message || 'Impossible de marquer cette notification comme lue.');
    } finally {
      setUpdatingId(null);
    }
  }

  async function handleMessageMarkAsRead(messageId) {
    setUpdatingMessageId(messageId);
    setActionError('');
    try {
      const updatedMessage = await markMessageAsRead(messageId);
      setMessages((current) =>
        current.map((message) =>
          message.id === messageId ? { ...message, read: updatedMessage.read } : message,
        ),
      );
    } catch (markError) {
      setActionError(markError.message || 'Impossible de marquer ce message comme lu.');
    } finally {
      setUpdatingMessageId(null);
    }
  }

  return (
    <div className="flex min-h-screen flex-col bg-canvas text-ink">
      <Header />
      <main className="mx-auto w-full max-w-[1128px] flex-1 px-4 py-10">
        <p className="text-sm font-semibold uppercase tracking-wide text-brand">Espace développeur</p>
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight text-ink">
          Messages et notifications
        </h1>
        <p className="mt-2 text-sm text-muted">
          Retrouvez les prises de contact des organisations et vos nouvelles opportunités.
        </p>
        {actionError && (
          <p className="mt-4 text-sm font-medium text-red-700" role="alert">
            {actionError}
          </p>
        )}

        {loading && (
          <Card className="mt-8 flex items-center justify-center gap-3 p-10" role="status">
            <Loader2 className="h-5 w-5 animate-spin text-brand" aria-hidden="true" />
            <span className="text-sm font-medium text-muted">Chargement...</span>
          </Card>
        )}

        {!loading && error && (
          <Card className="mt-8 p-6" role="alert">
            <p className="text-sm font-medium text-red-700">{error}</p>
          </Card>
        )}

        {!loading && !error && (
          <div className="mt-8 grid gap-8 lg:grid-cols-2">
            <section aria-labelledby="received-messages-title">
              <h2 id="received-messages-title" className="mb-4 flex items-center gap-2 text-xl font-bold">
                <Inbox className="h-5 w-5 text-brand" aria-hidden="true" />
                Messages reçus ({messages.length})
              </h2>
              {messages.length === 0 ? (
                <Card className="p-6 text-sm text-muted">Vous n’avez pas encore reçu de message.</Card>
              ) : (
                <div className="space-y-4">
                  {messages.map((message) => (
                    <Card
                      key={message.id}
                      className={`p-5 ${message.read ? '' : 'border-brand/40 bg-brand-soft/30'}`}
                    >
                      <div className="flex items-start justify-between gap-3">
                        <h3 className="font-bold text-ink">
                          {message.senderOrganisationName || 'Organisation'}
                        </h3>
                        <time className="shrink-0 text-xs text-muted" dateTime={message.sentAt}>
                          {formatDate(message.sentAt)}
                        </time>
                      </div>
                      <p className="mt-3 whitespace-pre-wrap text-sm leading-6 text-ink">
                        {message.content}
                      </p>
                      <div className="mt-3 flex justify-end">
                        {message.read ? (
                          <span className="text-xs font-semibold text-muted">Lu</span>
                        ) : (
                          <Button
                            type="button"
                            variant="outline"
                            loading={updatingMessageId === message.id}
                            disabled={updatingMessageId !== null && updatingMessageId !== message.id}
                            onClick={() => handleMessageMarkAsRead(message.id)}
                            className="!px-3 !py-2 !text-xs"
                          >
                            <MailCheck className="h-4 w-4" aria-hidden="true" />
                            Marquer comme lu
                          </Button>
                        )}
                      </div>
                    </Card>
                  ))}
                </div>
              )}
            </section>

            <section aria-labelledby="notifications-title">
              <h2 id="notifications-title" className="mb-4 flex items-center gap-2 text-xl font-bold">
                <Bell className="h-5 w-5 text-brand" aria-hidden="true" />
                Notifications ({notifications.length})
              </h2>
              {actionError && (
                <p className="mb-3 text-sm font-medium text-red-700" role="alert">
                  {actionError}
                </p>
              )}
              {notifications.length === 0 ? (
                <Card className="p-6 text-sm text-muted">Vous n’avez aucune notification.</Card>
              ) : (
                <div className="space-y-4">
                  {notifications.map((notification) => (
                    <Card
                      key={notification.id}
                      className={`p-5 ${notification.read ? '' : 'border-brand/40 bg-brand-soft/30'}`}
                    >
                      <div className="flex items-start justify-between gap-3">
                        <div className="flex min-w-0 items-start gap-3">
                          <Mail className="mt-0.5 h-5 w-5 shrink-0 text-brand" aria-hidden="true" />
                          <div>
                            <p className="font-semibold text-ink">{notification.message}</p>
                            <time
                              className="mt-1 block text-xs text-muted"
                              dateTime={notification.createdAt}
                            >
                              {formatDate(notification.createdAt)}
                            </time>
                          </div>
                        </div>
                        {!notification.read && (
                          <Button
                            type="button"
                            variant="outline"
                            loading={updatingId === notification.id}
                            disabled={updatingId !== null && updatingId !== notification.id}
                            onClick={() => handleMarkAsRead(notification.id)}
                            className="!px-3 !py-2 !text-xs"
                          >
                            <MailCheck className="h-4 w-4" aria-hidden="true" />
                            Marquer comme lue
                          </Button>
                        )}
                        {notification.read && (
                          <span className="shrink-0 text-xs font-semibold text-muted">Lue</span>
                        )}
                      </div>
                    </Card>
                  ))}
                </div>
              )}
            </section>
          </div>
        )}
      </main>
      <Footer />
    </div>
  );
}
